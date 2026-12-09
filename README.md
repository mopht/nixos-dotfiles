# NixOS 桌面配置

NixOS 桌面配置，系统与用户环境分别由 NixOS 模块和 Home Manager 声明，用 Flakes 组织。
Hyprland 的键位、窗口规则不在此仓库，见「项目结构」。

## 概览

| 项目 | 配置 |
|------|------|
| 操作系统 | NixOS unstable（27.05） |
| 包管理器 | Lix（Nix 分支） |
| 分区 | disko（GPT + Btrfs 子卷，PARTLABEL） |
| CPU 调度 | sched_ext（scx-loader，scx_lavd） |
| GPU 控制 | LACT（Intel Arc） |
| 桌面环境 | Hyprland（Wayland） |
| Shell | Nushell（默认）；Fish 备用；Carapace 补全；Starship 提示符 |
| 终端 | Kitty |
| 编辑器 | Neovim / Neovide / Helix |
| 浏览器 | Zen Browser |
| 输入法 | Fcitx5 + Rime（雾凇拼音） |
| 文件管理 | Nautilus / Yazi |
| 媒体播放 | mpv（Anime4K）/ MPD + rmpc |
| 登录 | greetd + UWSM |
| 代理 | Mihomo（TUN 模式 + `metacubexd` 面板 + 声明式覆写/订阅同步） |
| 密钥 | sops-nix（Age），密码 hash、弹幕过滤表、git 邮箱、Mihomo 订阅 |
| 密码 | Bitwarden 桌面版（浏览器内置密码管理器关闭） |
| 主题 | Caelestia Shell / adw-gtk3-dark / Papirus-Dark / Bibata |

## 硬件与存储

- CPU：Intel，支持 VT-x/KVM（加载 `kvm-intel`）；未配置 libvirt/QEMU；开启 Intel 微码更新
- GPU：Intel Arc A750（`56a1`），`xe` 驱动，VA-API 硬解，含 32 位
- 内核：`linuxPackages_zen`
- 引导：systemd-boot，超时 1s（启动时按住方向键可以进入），保留 10 代（每代另有 conservative 变体，菜单约 21 项），禁止编辑内核参数，带 memtest86；开启 Automatic Boot Assessment（`bootCounting`，新代际 3 次尝试，起不来自动回退）；另有 `specialisation.conservative` 启动项（稳定内核、i915、关闭 scx/LACT）
- machine-id：内核参数 `systemd.machine_id=firmware`（见「系统维护」）
- 交换：仅 zram（内存 50%，zstd），`vm.swappiness = 180`、`vm.page-cluster = 0`
- 根文件系统：Btrfs，`compress=zstd`、`noatime`、`discard=async`；分区与挂载点由 `hosts/desktop/disko.nix` 声明, 没有备份盘（没钱）
- `/tmp`：tmpfs，上限 4G

### 分区

分区与挂载点由 `hosts/desktop/disko.nix` 里的 disko 配置声明，设备路径用 PARTLABEL（`/dev/disk/by-partlabel/...`）：配置里给每个分区声明了 `label`（`ESP`/`root`/`Game`/`Music`）。切换这份配置**不会重新分区**，只是由 disko 生成 `fileSystems`；真正装机/重装时才执行 disko。

| 挂载点 | 类型 | 说明 |
|--------|------|------|
| `/` | Btrfs 子卷 `@` | 系统根目录 |
| `/home` | Btrfs 子卷 `@home` | 用户目录，参与 Snapper 快照 |
| `/boot` | VFAT | EFI 分区 |
| `~/Game` | Btrfs（独立分区） | 游戏存储，`compress=zstd:1`、`nofail` |
| `~/Music` | Btrfs 子卷 `music`（独立分区） | 音乐，参与 Snapper 快照 |
| `~/.cache` | Btrfs 子卷 `@cache` | 缓存，不参与 `/home` 快照 |
| `~/.var` | Btrfs 子卷 `@var` | 应用数据（Steam、NixPak 沙盒等），不参与 `/home` 快照 |
| `~/.local/share/atuin` | Btrfs 子卷 `@atuin` | Atuin 历史数据库，不参与 `/home` 快照 |

`@`/`@home`/`@cache`/`@var`/`@atuin` 都在 nvme0n1 上；`~/Game`、`~/Music` 在 sda 的两个分区上。`@var`、`@atuin` 是嵌套挂载的子卷，Snapper 对 `/home` 打快照时不会包含它们的内容。`~/.local/share/Steam` 是指向 `~/.var/steam` 的符号链接；QQ、WeChat、Spotify 迁入 NixPak 后数据直接落在 `~/.var/app/com.nixpak.*`（仍在 `@var` 内），不再额外建 `~/.var/flatpak`、`~/.var/qq-config` 与对应符号链接。

### 独立子卷（快照排除）

`~/.cache`、`~/.var`、`~/.local/share/atuin` 是独立子卷（`@cache`/`@var`/`@atuin`），所以 `/home` 的 hourly 快照不会包含它们的内容。disko 配置里已声明，装机时由 disko 创建；已有系统要先建子卷并迁移数据（`btrfs subvolume create` + `cp --reflink=auto`），再 `nh os switch`。

NixPak 应用的持久化目录默认就在 `~/.var/app/` 下，直接落在 `@var` 子卷里；`~/.var/steam` 则是 `@var` 里的普通目录，`systemd.tmpfiles` 负责建目录并创建：

```text
~/.local/share/Steam -> ~/.var/steam
```

这样 Steam 与 NixPak 沙盒应用的数据都留在同一个 `@var` 子卷里，`/home` 快照不复制这些大体积应用数据（Steam 只保存一个符号链接）。

Atuin 18.24 仍会优先使用遗留的 `~/.atuin/data`，不会因为挂载了 `@atuin` 就自动切过去。要让它使用 `~/.local/share/atuin`，需要先停止 Atuin，把 `~/.atuin/data/*` 移到 `~/.local/share/atuin/`，再把 `~/.atuin` 改名为 `~/.atuin.bak`；之后 `atuin info` 的 `client db path` 应变成 `~/.local/share/atuin/history.db`，不再出现 legacy 路径警告。

### 快照与校验

- Snapper：`home`（`/home`）保留 5h/7d/2w/2m，`music`（`~/Music`）保留 2h/7d/2w/2m；每小时打点，每天清理；`@cache`/`@var`/`@atuin` 是嵌套子卷，不进入 `/home` 快照
- autoScrub：每月一次，覆盖 `/`（含 `@home`）、`~/Game`、`~/Music`

## 项目结构

```
.
├── flake.nix                              # 入口，定义 inputs、outputs、checks、devShells、formatter
├── flake.lock
├── .gitignore                             # result / result-* / *.hm-bak / .direnv
├── .sops.yaml                             # sops 加密规则与公钥
├── secrets/
│   └── secrets.yaml                       # Age 密文
│
├── hosts/
│   └── desktop/
│       ├── default.nix                    # 主机入口：导入模块、i2c、ydotool/uinput udev
│       ├── boot.nix                       # systemd-boot、bootCounting、zen 内核、kernel 参数、console
│       ├── performance.nix                # zram、vm sysctl、scx-loader
│       ├── disko.nix                      # 分区/子卷/挂载点（disko，PARTLABEL）
│       ├── gpu.nix                        # Intel Arc A750：xe、VA-API、32 位、LACT
│       ├── hardware.nix                   # 内核模块、CPU 微码、非自由固件（分区已移到 disko.nix）
│       ├── mounts.nix                     # ~/.cache/~/.var/@atuin tmpfiles，Steam 符号链接
│       ├── specialisations.nix            # conservative 启动项（稳定内核/i915/无 scx/LACT）
│       └── storage.nix                    # Snapper 与 btrfs autoScrub
│
├── system/
│   ├── core.nix                           # 时区、文档、tmpfs /tmp、用户与组、只读 /etc overlay + userborn、sudo、journald/coredump/oomd
│   ├── nix.nix                            # Lix、nix 设置、optimise、nh、overlay、comma
│   ├── pkgs.nix                           # 系统包、nix-ld、AppImage
│   ├── sops.nix                           # sops-nix
│   ├── network.nix                        # 网络（NM + iwd 认证、resolved、keyfile 路径）、BBR、防火墙、打印、Avahi
│   ├── mihomo.nix                         # Mihomo：订阅拉取/合并、TUN、定时更新、Meta 网卡防火墙放行
│   ├── desktop/
│   │   ├── default.nix                    # 导入
│   │   ├── hyprland.nix                   # Hyprland/UWSM、会话变量、Portal、polkit、dconf
│   │   ├── greetd.nix                     # greetd 自动登录、GNOME Keyring
│   │   ├── services.nix                   # udisks2/gvfs/fwupd/smartd/upower、Sunshine
│   │   └── fcitx5.nix                     # Fcitx5 + Rime
│   └── hardware/
│       ├── audio.nix                      # PipeWire、power-profiles-daemon
│       ├── bluetooth.nix                  # 蓝牙、xpadneo
│       └── gaming.nix                     # Steam、Gamescope、Proton GE
│
└── home/
    ├── default.nix                        # 入口
    ├── services.nix                       # KDE Connect、btop、polkit agent、剪贴板、EasyEffects、udiskie
    ├── desktop/
    │   ├── caelestia.nix                  # Caelestia Shell、hyprsunset
    │   ├── fcitx5.nix                     # 输入法 profile 与 rime 配置
    │   ├── fcitx5/                        # profile、default.custom.yaml
    │   ├── mime.nix                       # xdg.mimeApps、OnlyOffice 的 xcb 启动项
    │   └── theme.nix                      # GTK/Qt 主题、光标、暗色、字体回退
    ├── packages/
    │   ├── default.nix                    # 导入
    │   ├── apps.nix                       # GUI 应用
    │   ├── cli.nix                        # CLI 工具、截图脚本
    │   ├── dev.nix                        # 编辑器/LSP、jj、Python
    │   ├── fonts.nix                      # 字体与 fontconfig
    │   ├── localsend.nix                  # LocalSend 包装（绕上游 LD_LIBRARY_PATH 问题）
    │   └── media.nix                      # Anime4K、ffmpeg、yt-dlp、go-musicfox
    ├── shell/
    │   ├── default.nix                    # Nushell、Fish、Atuin、Carapace、Zoxide、Eza、Starship、direnv
    │   └── starship.toml
    └── apps/
        ├── browser.nix                    # Zen Browser、ff2mpv
        ├── editor.nix                     # Helix、clangd 配置
        ├── git.nix                        # git、difftastic、lazygit
        ├── terminal.nix                   # Kitty
        ├── file-manager.nix               # Yazi（外框用 nixpkgs full-border + 一行补丁）
        ├── caelestia-yazi-theme.toml      # Caelestia 原生用户模板 → Yazi flavor
        ├── media/
        │   ├── default.nix                # 导入
        │   ├── mpv.nix                    # mpv + Anime4K + 弹幕
        │   ├── music.nix                  # MPD + rmpc + mpdris2
        │   ├── obs.nix                    # OBS + 插件
        │   └── swayimg.nix                # swayimg Lua 配置
        └── nixpak.nix                     # NixPak 沙盒（QQ、WeChat、Spotify）
```

Hyprland 配置在 [hyprland-dotfiles](https://github.com/mopht/hyprland-dotfiles)，需 clone 到 `~/.config/hypr`。
`~/.config/hypr/scheme/current.lua` 由 caelestia 换配色时生成，不入库。

## Flake 输入

| Input | 说明 |
|-------|------|
| [nixpkgs](https://github.com/NixOS/nixpkgs)（unstable） | 软件包源 |
| [home-manager](https://github.com/nix-community/home-manager) | 用户环境 |
| [nixpak](https://github.com/nixpak/nixpak) | Bubblewrap 应用沙盒 |
| [nix-index-database](https://github.com/nix-community/nix-index-database) | nix-index 数据库，并提供 `comma`（`,` 命令） |
| [moonbit-overlay](https://github.com/moonbit-community/moonbit-overlay) | MoonBit 工具链 |
| [caelestia-shell](https://github.com/caelestia-dots/shell) | Hyprland 桌面 Shell |
| [zen-browser](https://github.com/0xc000022070/zen-browser-flake) | Zen Browser |
| [sops-nix](https://github.com/Mic92/sops-nix) | Secrets（Age/sops） |
| [disko](https://github.com/nix-community/disko) | 声明式分区（`hosts/desktop/disko.nix`） |

所有输入都 `follows` 本仓库的 nixpkgs；`zen-browser` 另外 follows `home-manager`。

输出：`nixosConfigurations.mopht`（主机名与用户名同名，`nh os switch` 默认按本机 hostname 选配置），外加 `checks`（系统 toplevel 与 Home Manager activation）、`devShells.default`（维护本仓库）和 `formatter`（nixfmt-tree）。各语言工具链不在本仓库，在 `~/Project/<语言>/flake.nix`。

## 系统维护

- `systemd-oomd`：内存压力高时终止进程
- `/etc` 用 overlay 且设为只读（`system.etc.overlay.mutable = false`），配合 `services.userborn` 在开机时按声明写用户/组；用户密码文件落在 `/var/lib/nixos`
- 只读 `/etc` 的连带项：NetworkManager 的连接改存 `/var/lib/NetworkManager/system-connections`，lactd 的配置改存 `/var/lib/lact`（见下）
- `nix.optimise`：每周日 20:00 去重 store
- `fwupd`、`smartd`：固件更新、磁盘健康
- `udisks2`、`gvfs`、`udiskie`：外置存储自动挂载与托盘/通知
- `upower`、`power-profiles-daemon`：电源与性能档位
- 开启 `sudo-rs`，关闭 pwfeedback（输密码不显示星号）
- 调度：`scx-loader` + sched_ext，默认 `scx_lavd`（游戏/交互低延迟），可用 `scxctl` 在线切换
- GPU：`services.lact` 管理 Intel Arc 的风扇曲线/功耗/频率/监控；只读 `/etc` 下 lactd 无法写 `/etc/lact`，配置改存 `/var/lib/lact/config.yaml`（`LACT_DAEMON_CONFIG_DIR` + `StateDirectory`）
- 保守启动：`specialisation.conservative`，使用稳定内核、`i915`（`xe.force_probe=!56a1`），并关闭 `scx-loader` 与 LACT；systemd-boot 菜单显示为 `NixOS (conservative)`
- machine-id：只读 `/etc` 下默认每次启动生成临时 ID，这里用内核参数 `systemd.machine_id=firmware` 固定，否则 journald 会把每次启动当成不同机器
- 分区：`hosts/desktop/disko.nix` 声明 nvme0n1（ESP + `@`/`@home`/`@cache`/`@var`/`@atuin`）和 sda（`~/Game`、`~/Music`）的 GPT 布局（PARTLABEL）与 Btrfs 子卷；NixOS 只消费 disko 生成的 `fileSystems`，切换配置不会重分现有盘，装机/重装才跑 disko
- TRIM：Btrfs 各卷用 `discard=async` 实时回收，`services.fstrim` 关闭，避免每周重复轮询
- 启动评估：`bootCounting` 让起不来的新代际连扣 3 次后自动跳过，回退到上一代
- polkit 代理 + GNOME Keyring：greetd 登录时由 PAM 解锁
- 剪贴板：cliphist（文本/图片）、wl-clip-persist、wl-clipboard
- 清理：系统层 `programs.nh.clean` 每周执行 `nh clean all`，保留 14 天且至少 10 代（统一清理系统代、用户代与 store）
- 日志：journald 持久化，上限 1G，`journalctl -b -1` 可查上次启动
- 文档：关掉 NixOS manual 与 nixpkgs 包文档，man 缓存保留；Home Manager 的 man 页关闭
- Nix：Lix，`trusted-users` 加当前用户，`substituters` 加 nix-community 缓存，daemon 用 batch CPU 与 idle IO 调度
- D-Bus：`dbus-broker`
- 网络栈：BBR 拥塞控制 + `fq`，防火墙后端 `nftables`
- `comma`：`,` 后接包名即可临时运行（来自 nix-index-database）
- AppImage 支持 + `nix-ld`：预置一段 GTK/Qt/X11/Vulkan 动态库，外部二进制能直接跑
- 系统包：`git`/`wget`、`material-symbols`、`Papirus` 图标、`wsdd`（WS-Discovery）；语言工具链在 devShell 里，不占系统闭包

## 桌面环境

- Hyprland + UWSM；greetd 开机以当前用户自动登录（`initial_session`），进桌面时由 caelestia lock 锁定，注销后回到 agreety 登录提示
- `xdg.portal` 以 hyprland + gtk 为主，`NIXOS_OZONE_WL = 1` 让 Electron 走 Wayland
- Qt6 应用走 `QT_QPA_PLATFORM=wayland;xcb`（缺失 Wayland 插件时回退 xcb）；OnlyOffice 自带 Qt5，单独钉回 xcb
- Caelestia Shell（Quickshell），配色由 caelestia 生成；24 小时制、摄氏、天气地点 shanwei、壁纸目录 `~/Pictures/Wallpapers`
- 输入法：Fcitx5 + Rime 雾凇拼音（`rime-ice`），profile 与 `default.custom.yaml` 由 Home Manager 管理
- 主题：adw-gtk3-dark（dconf `prefer-dark`）、qtengine + Darkly、Papirus-Dark、Bibata-Modern-Classic 24px
- 字体：Maple Mono NF CN / Cascadia Code，Noto Sans CJK，Noto Serif / Noto Serif CJK，Noto Color Emoji；`fontconfig.defaultFonts` 固定中文/等宽/emoji 回退顺序
- 终端：Kitty（背景 0.45、字号 17、行高 +7px、beam 光标），shell 默认为 Nushell
- 文件：Yazi（Joshuto 风格三栏、外层直角边框、`size` 行模式、透明状态栏；图标用 Caelestia 色板上色；配色走 Caelestia 原生 user template，scheme 变化时 Caelestia 自己展开到 `~/.local/state/caelestia/theme/yazi-flavor.toml`，重启 Yazi 生效）
- 夜间：hyprsunset（`services.hyprsunset`），07:00 恢复（identity）、18:30 降到 3500K
- 截图：`grim` + `slurp` → `satty`；`Print` 全屏、`SUPER+SHIFT+S` 选区（不再走 caelestia 内置的 swappy 流程）
- 默认程序：`xdg.mimeApps`（浏览器 Zen、PDF Sioyek、图片 swayimg、音视频 mpv、压缩包 File Roller、磁力 qBittorrent、目录 Nautilus、Markdown Typora、文档 OnlyOffice）

## 应用

### 浏览器

- Zen Browser：`ff2mpv-rust` 可以把网页视频交由 mpv 播放
- 策略：关遥测、体验研究、Pocket、内置更新、密码管理器（密码存 Bitwarden）
- 图形：Wayland 分数缩放、VA-API、WebRender
- 界面：透明标签栏，隐藏 tabbar/toolbar，workspaces 续用上次状态
- container：Personal / Dev / Media（强制启用）
- 搜索关键字：`@nix`、`@opt`、`@gh`、`@b`，默认 Google，隐藏 Bing/eBay

### 多媒体

- 音频：PipeWire，含 PulseAudio/ALSA 兼容
- MPD：PipeWire 输出，音乐在 `~/Music/file`，列表在 `~/Music/playlists`；客户端 rmpc、go-musicfox，`mpdris2-rs` 提供 MPRIS 控制
- mpv：Vulkan + Wayland（`gpu-next` + `waylandvk`）+ VA-API
  - Anime4K：L 档 `Ctrl+1/2/3`，VL 档 `Ctrl+5/6/7`，`Ctrl+0` 清除
  - 弹幕 uosc-danmaku，过滤表来自 sops（`/run/secrets/danmaku-filter`）；yt-dlp 复用 Zen 的 cookies
  - 插件：uosc、thumbfast、quality-menu、playlistmanager、mpris、evafast、memo、smartskip、reload
- OBS：VA-API 编码 + wlrobs、背景移除、PipeWire 音频采集
- swayimg：Lua 配置，画廊 `g`、幻灯片 `s`，`h`/`l` 切图，`Delete` 进回收站
- EasyEffects、Nautilus（file-roller、ffmpegthumbnailer）
- Spotify：NixPak（`com.nixpak.Spotify`）

### 游戏

- Steam：Remote Play、Gamescope session
- Proton GE（`extraCompatPackages`）
- Gamescope `capSysNice`，GameMode
- MangoHud + GOverlay：帧率/温度叠层与图形化配置，Steam 启动项写 `mangohud %command%`
- CPU 调度：sched_ext + `scx_lavd`（`scx-loader`），降低游戏卡顿；GPU 侧用 LACT 调风扇/功耗
- Steam 手柄/VR 的 udev 规则，xpadneo 接 Xbox 手柄
- umu-launcher、PrismLauncher

### 开发

语言工具链不再装进 Home Manager，也不放在本仓库：每个语言目录 `~/Project/<语言>/` 有自己的 `flake.nix`，目录里的 `.envrc` 直接 `use flake`。`nixos-config` 只保留 `devShells.default` 用来维护仓库本身。

| 语言 | 工具 / flake |
|------|------|
| Rust | rustc, cargo, rust-analyzer（`~/Project/rust`） |
| Haskell | GHC, cabal-install, HLS, cabal2nix（`~/Project/haskell`） |
| C/C++ | GCC, clang-tools, libc++（含 libcxxClang）, CMake, GDB, Ninja（`~/Project/cpp`） |
| JS/TS | Node.js, Bun, esbuild, typescript-language-server（`~/Project/js`、`tspp`、`sena_music`） |
| Nix | nixd（`nix fmt` 用 nixfmt-tree）（`~/nixos-config#default`） |
| MoonBit | moonbit-bin（overlay，`~/Project/moonbit`） |
| Koka | koka, tree-sitter-koka（`~/Project/koka`） |
| Idris 2 | idris2, idris2Lsp（`~/Project/idris2`） |
| Scheme | MIT/GNU Scheme, Guile, scheme-langserver, guile-lsp-server（`~/Project/scheme`） |
| Lua | lua-language-server（仍在 Home Manager） |
| PureScript | purescript, spago-legacy（`~/Project/purescript`） |
| Prolog | swi-prolog（`~/Project/prolog`） |
| C# | dotnet-sdk（`~/Project/tre`） |
| Python | python3（pillow、pillow-heif、rawpy、pyvips、pyzmq、python-pptx），仍在 Home Manager |

- 默认编辑器：Neovim/Neovide（`$EDITOR`/`$VISUAL`）
- Helix：`mtheme`（继承 everforest_dark），相对行号，`j.k` 退出插入，`Ctrl+hjkl` 切窗口
- Lazygit、jujutsu + lazyjj、gh、Typora、sioyek、tree-sitter、mutagen
- direnv + nix-direnv：各语言目录的 `.envrc` 用本地 flake 建 GC root，`~/Project/.envrc` 兜底用 `~/nixos-config#default`；也可以手动在目录里 `nix develop`
- clangd：C17 / C++26（libc++），配置写在 `~/.config/clangd/config.yaml`
- AI 工具：DeepSeek Harness、Antigravity CLI

### 其他工具

- 通信：Telegram，QQ / WeChat（NixPak），TeamSpeak 6，KDE Connect，LocalSend
- 下载：qBittorrent（磁力/种子默认）
- 文档：OnlyOffice、Typora、Sioyek
- 图像：swayimg、Upscayl、satty
- 密码：Bitwarden（桌面版）
- 系统：Mission Center、btop、fastfetch、pavucontrol、ddcutil、brightnessctl、libqalculate、hyprpicker、ydotool
- 排查：dig（DNS）、yq、smartctl、nvme-cli、compsize（Btrfs 压缩率）
- 文件：trash-cli、ouch、p7zip、unar/unzip、exfatprogs、fd、ripgrep、fzf、bat、jq

## 网络

- NetworkManager，Wi-Fi 后端为 iwd（实验性，`wifi.backend = "iwd"`）
- iwd 只负责认证：`EnableNetworkConfiguration = false`，IP/DHCP 与 DNS 都交给 NetworkManager（`dhcp = internal`）+ systemd-resolved
- NM 的 keyfile 连接目录改到 `/var/lib/NetworkManager/system-connections`，绕开只读 `/etc`
- 代理：`system/mihomo.nix` 里的 `services.mihomo`（`Meta` TUN 网卡、`127.0.0.1:7890` mixed-port、`127.0.0.1:9097/ui` `metacubexd` 面板）；`mihomo-sub-update` 定时拉取 `/run/secrets/mihomo-subscribe` 订阅，保留机场策略组与规则并用 `yq-go` 合并声明式 `sniffer` / `dns` / `tun` 覆写至 `/var/lib/mihomo-sub/config.yaml`
- 蓝牙：Caelestia 状态栏/控制中心管理（未装 Blueman）、xpadneo
- KDE Connect：1714–1764
- LocalSend：53317
- 主机名与用户名一致（`mopht`）：`nh` / `nixos-rebuild` 默认用本机 hostname 去 `nixosConfigurations` 里挑配置，flake 输出名也由 `username` 生成
- mDNS 只由 avahi 提供：`services.resolved.settings.Resolve.MulticastDNS = false`，避免 resolved 与 avahi 抢主机名（表现为 avahi 一路退化成 `mopht-2.local`、`-3.local`）
- Avahi：`openFirewall`（5353）；CUPS 打印；usbmuxd（iOS 设备）
- Sunshine：按需启动，未开机自启，端口由模块自行放行

## 使用

### 首次部署

```bash
git clone https://github.com/mopht/nixos-dotfiles.git ~/nixos-config
sudo nixos-rebuild switch --flake ~/nixos-config#mopht
```

`nh` 的 `flake` 指向 `/home/${username}/nixos-config`（见 `system/nix.nix`），换目录要同步改。

### 用 disko 装机/重装

**会清空目标盘**；已有系统切配置不需要跑这个。

```bash
sudo nix run github:nix-community/disko -- --mode destroy,format,mount --flake .#mopht
sudo nixos-install --flake .#mopht
```

### 日常更新

```bash
nix flake update

# 大更新（内核/nixpkgs）建议先 boot，重启验证后再 switch
nh os switch
# nh os boot / nh os rollback

# 提交前求值 + 构建校验
nix flake check
```

新增文件要 `git add`，否则 flake 看不到。

`bootCounting` 开着时，起不来的新代际会被自动跳过（3 次尝试）；要立即回退仍用 `nh os rollback`。

### 开发环境

```bash
cd ~/Project/haskell
direnv allow          # 每个语言目录一次；之后子目录继承

# 进入目录后可以直接用本地 devShell
nix develop

# 维护 nixos-config 本身时
cd ~/nixos-config
nix develop           # devShells.default
```

每个语言目录有自己的 `flake.nix`；自带 flake 的项目（`haskell/tls`、`haskell/echoserver`、`haskell/lensstart`）在自己的 `.envrc` 里 `use flake`，优先于语言目录的 flake。

### 格式化

```bash
nix fmt
```

## 密钥管理

- 密文在 `secrets/secrets.yaml`，Age 加密，recipients 为 `user_age` 与 `user_ssh`
- `user-passwd`：`hashedPasswordFile`，`neededForUsers`
- `danmaku-filter`：mpv 弹幕过滤表，owner 为当前用户，`mode = 0400`，路径 `/run/secrets/danmaku-filter`
- `git-email`：git 提交邮箱，内容是 `[user] email` 片段，owner 为当前用户，`mode = 0400`；Home Manager 用 `programs.git.settings.include.path` 引入 `/run/secrets/git-email`，邮箱不再写进配置文件
- `mihomo-subscribe`：Mihomo 机场订阅链接，owner 为当前用户，`mode = 0400`，供 `mihomo-sub-update` 服务拉取订阅
- 编辑：`sops secrets/secrets.yaml`（默认读 `~/.config/sops/age/keys.txt`）
- sops-nix 开机时用 `/var/lib/sops-nix/key.txt` 解密；两个 key 都是 recipient，换机前都要备份

## 移植说明

1. 分区/挂载：改 `hosts/desktop/disko.nix`（`device`、`label`、分区大小、子卷与挂载选项）。设备路径走 `/dev/disk/by-partlabel/<label>`，四个分区名是 `ESP`/`root`/`Game`/`Music`；换盘时保持 `label` 与实际 PARTLABEL 一致即可，也可以把 `label` 换成 `uuid = "<PARTUUID>"`。`hardware.nix` 只保留内核模块/CPU 微码，重新生成时别把 `fileSystems` 带回来；`mounts.nix` 负责 `~/.cache`、`~/.var`、`@atuin` 的 tmpfiles，以及 Steam 到 `~/.var/steam` 的符号链接；Snapper/autoScrub 在 `storage.nix`。`~/Music` 要是独立子卷，Snapper 才能快照；`~/.cache`、`@var`、`@atuin` 由 disko 建，手工补法见上文「独立子卷」。
2. 用户名：在 `flake.nix` 顶部的 `let username` 定义一次，通过 `specialArgs` / `extraSpecialArgs` 传给所有 NixOS 与 Home Manager 模块，目录路径都由它派生（密码 secret 名固定为 `user-passwd`，git 邮箱在 sops 的 `git-email` 里）。
3. 密钥：`nh os switch` 会卡在 `sops-install-secrets`。删掉 `system/sops.nix` 里的四个 secret（`user-passwd`、`danmaku-filter`、`git-email`、`mihomo-subscribe`）和 `hashedPasswordFile`（登录后自己 `passwd`，mpv 的 `blacklist_path`、`home/apps/git.nix` 的 `include.path` 与 `system/mihomo.nix` 的订阅服务相应去掉），或者把自己的 age 公钥加进 `.sops.yaml` 再 `sops updatekeys`（之后能解密你所有 secret）。
4. Hyprland 配置要 clone 到 `~/.config/hypr`，否则没键位；`~/.config/caelestia` 由 Home Manager 生成。
5. 个人项：`xdg.mimeApps`、防火墙端口、`home/apps/*` 的软件列表按需增删。

改完 `nh os switch`。

## NixPak 沙盒

| 应用 | App ID | 沙盒补充 |
|------|--------|----------|
| QQ | `com.nixpak.QQ` | 隔离 Xvfb 接管虚拟 X11，规避复制时 `XOpenDisplay(NULL)` 崩溃 |
| WeChat | `com.nixpak.WeChat` | 原生 Wayland + `text-input-unstable-v3`，隔离 `.xwechat` / `xwechat_files`，读写 `~/Downloads`，只读挂载硬件/系统标识避免登录风控 |
| Spotify | `com.nixpak.Spotify` | 放行 `org.mpris.MediaPlayer2.spotify`，只读访问 `~/Music` |

公共沙盒规则与桌面包装器统一放在 [nixpak.nix](home/apps/nixpak.nix)，应用数据落在 `~/.var/app/com.nixpak.*`（仍在 `@var` 子卷中）；原 Flatpak 与 `~/.var/qq-config` 软链已移除。

## 许可

个人配置，仅供参考。
