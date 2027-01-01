# nixos-config

自用 NixOS 桌面配置（Flakes + Home Manager，采用 `flake-parts` + `import-tree` Dendritic 架构），跑在 Intel i3-12100F + Intel Arc A750 台式机上。Hyprland 配置放在 [hyprland-dotfiles](https://github.com/mopht/hyprland-dotfiles)（`flake = false`），Neovim 配置以 `mnw` 打包放在 [nvim-dotfiles](https://github.com/mopht/nvim-dotfiles)。

## 概览

| 项目 | 配置 |
|------|------|
| 系统 | NixOS unstable（27.05），`cachyos-latest-lto-x86_64-v3`，`ntpd-rs`（NTS） |
| Nix | Determinate Nix（`lazy-trees`、`eval-cores = 0`、`use-cgroups`、`auto-allocate-uids`、`fallback`、`use-xdg-base-directories`、`channel.enable = false`）+ `angrr` |
| 引导 | Lanzaboote（Secure Boot + `measuredBoot`/`systemd-pcrlock` 锁定 PCR `0/4/7`，保留 4 代 + `bootCounting` 3 次失败自动回退，另带 `conservative` 保守启动项） |
| 根文件系统 | `/` 用 `tmpfs`（8G）、`/tmp` 用 `tmpfs`（50%）、`/etc` overlay + `nixos-init`，`preservation` 持久化系统状态到 `/persist`，`/home` 独立子卷 |
| 分区与快照 | `disko`（GPT + LUKS2 + Btrfs，`by-id` + `PARTLABEL`），`btrbk` 按小时快照 `/home`、`/persist` 与 `~/Music`，`beesd` 对 `nvme0` 后台块级去重 |
| 调度与硬件 | `sched_ext`（`scx_lavd`）、`bpftune`、`irqbalance`、`zram`、`systemd-oomd`、LACT（Arc `xe` 驱动）、`ntsync` |
| 桌面 | SDDM（SilentSDDM / Wayland）+ UWSM + Hyprland + Caelestia Shell + sunsetr |
| Shell / 终端 | Nushell（Starship / Carapace / Atuin / Zoxide / Television + `nix-search-tv`）+ Kitty + Fastfetch |
| 编辑器 | Neovim（`mnw` 打包自 `nvim-dotfiles`）/ Neovide / Helix |
| 文件管理 | Luciole（默认文件管理器与 Portal 选择器）+ Yazi（`full-border` / `ouch` / `mediainfo`） |
| 浏览器 / 输入法 | Zen Browser（声明式扩展 + `ff2mpv`）、Fcitx5 + Rime 雾凇拼音（跟随 Caelestia 配色并自动重载） |
| 媒体 | mpv（Vulkan + VA-API + Anime4K + 弹幕）、MPD + rmpc / go-musicfox、OBS、swayimg |
| 代理与密钥 | Mihomo（TUN + `metacubexd` + 定时合并订阅 + 休眠唤醒自动恢复）、sops-nix（Age） |

## 结构

```text
.
├── flake.nix                  # 入口：inputs + flake-parts.lib.mkFlake (import-tree ./modules)
├── secrets/secrets.yaml       # sops Age 密文
└── modules/                   # Dendritic 切面模块
    ├── _assets/               # 静态资源：主题模板、fcitx5、sddm 头像、starship.toml、ASCII logo
    ├── flake/                 # Flake 元信息、formatter、devShell、checks
    ├── core/                  # 系统基础切面：boot、core、nix、performance、preservation、sops、network、mihomo、pkgs、audio/bluetooth/gaming
    ├── desktop/               # 跨层桌面与用户切面：hyprland、fcitx5、caelestia、theme、mime、shell、packages、apps/
    └── hosts/desktop/         # 本机（disko、gpu、hardware、mounts、specialisations、storage）与主机装配
```

Flake 输入除 `luciole`（`cachix` 分支命中 `noctalia.cachix.org`）、`nix-cachyos-kernel`（`release` 分支命中 `cache.lantian.pub/lantian`）和 `determinate`、`preservation`、`import-tree` 外，其余均 `follows` 本仓库的 `nixpkgs`。

## 存储与持久化

nvme0 分区（ESP + LUKS2 加密 Btrfs）由 [modules/hosts/desktop/disko.nix](modules/hosts/desktop/disko.nix) 声明，换配置不会重新分区，只生成挂载项；装机时才跑 disko。sda（`~/Game`、`~/Music`）不交由 disko 管理，由 [modules/hosts/desktop/mounts.nix](modules/hosts/desktop/mounts.nix) 按 `PARTLABEL` 挂载。

| 挂载点 | 位置 | 说明 |
|--------|------|------|
| `/` | `tmpfs`（8G） | 每次重启清空 |
| `/tmp` | `tmpfs`（50%） | 临时文件与构建缓存 |
| `/boot` | nvme0 `ESP`（VFAT，612M，`0077`） | EFI 与 Lanzaboote 签名 UKI |
| `/nix` | nvme0 `@nix` | Nix store |
| `/persist` | nvme0 `@persist` | `preservation` 持久化目录（`neededForBoot`），参与 `btrbk` 快照 |
| `/home` | nvme0 `@home` | 用户目录，参与 `btrbk` 快照 |
| `~/.cache` / `~/.var` / `~/.local/share/atuin` | nvme0 `@cache` / `@var` / `@atuin` | 嵌套子卷，自动排除出 `/home` 快照 |
| `~/Game` / `~/Music` | sda 独立分区 | 游戏与音乐（`~/Music` 参与 `btrbk` 快照） |
| `/btrfs/nvme` / `/btrfs/music` | 对应卷 `subvolid=5` | 顶层根挂载点，供 `btrbk` 统一存放快照到 `snapshots/` |

- `preservation` 基础目录配置在 [modules/core/preservation.nix](modules/core/preservation.nix)，其余按切面就近声明在各自模块里，只持久化 `/var/log` 和系统级 `/var/lib/*`（含 `nixos`、`userborn`、`sbctl`、`pcrlock.d`、`sddm`、`NetworkManager`、`iwd`、`bluetooth`、`mihomo-sub`、`private`、`lact`、`cups`、`lockdown` 等）。
- `~/.local/share/Steam` 软链到 `~/.var/steam`，NixPak 应用数据落在 `~/.var/app/com.nixpak.*`，都不进 `/home` 快照。
- `machine-id` 通过内核参数 `systemd.machine_id=firmware` 固定，避免 `tmpfs` 重启后 journald 换 ID。
- Btrfs 各卷统一 `compress=zstd`、`noatime`、`discard=async`；每月自动 scrub `/persist`、`~/Game`、`~/Music`；`smartd` 定时自检并在磁盘 ≥55°C 时发桌面告警。

## 桌面与常用功能

- **动态配色**：Caelestia 换壁纸/配色时会通过原生模板同步刷新 Kitty、Yazi、Luciole、Fcitx5 与 btop；Kitty 与 Fcitx5 均由 `systemd.user.paths` 监听主题文件变更自动热重载。
- **截图 / OCR / 录屏**：
  - `Print` / `SUPER+SHIFT+S`：`grim` + `slurp` -> `satty` 标注
  - `SUPER+SHIFT+O`：框选区域 OCR（`tesseract` 中英日）并写入剪贴板
  - `SUPER+SHIFT+R`：框选区域录屏（`wl-screenrec`，HEVC 保存到 `~/Videos/Recordings`，再按停止）
- **mpv**：Anime4K 预设 `Ctrl+1/2/3`（L 档）、`Ctrl+5/6/7`（VL 档）、`Ctrl+0` 清除；弹幕过滤表来自 sops。
- **游戏**：Steam + Proton GE + 自定义 165Hz Gamescope Session（`--adaptive-sync`，支持“回到桌面”直切 Hyprland）+ GameMode + `ntsync` + `scx_lavd`；`.exe` 文件已关联 `umu-launcher`；LACT 控制显卡风扇与功耗。
- **NixPak 沙盒**（[modules/desktop/apps/nixpak.nix](modules/desktop/apps/nixpak.nix)）：QQ（`com.nixpak.QQ`，独立 Xvfb 规避复制崩溃）、WeChat（`com.nixpak.WeChat`，原生 Wayland）与 TeamSpeak（`com.nixpak.TeamSpeak`）。
- **开发**：各语言工具链不在本仓库，分别放在 `~/Projects/<语言>/flake.nix`，靠 `direnv` + `nix-direnv` 加载；Git 与 Jujutsu 共用 sops `user-email.toml` 模板并启用 SSH 提交签名，SSH 接入 Bitwarden SSH Agent（`~/.bitwarden-ssh-agent.sock`）并启用 `ControlMaster` 复用；本仓库的 `devShells.default` 仅用于维护配置本身。

## 日常维护与备忘

```nu
nh os switch                 # 构建并切换
nh os boot                   # 仅写入启动项（改挂载/引导时用）
nix fmt                      # nixfmt-tree 格式化
nix flake check --no-build   # 检查求值
sudo sbctl status            # 查看 Secure Boot 与密钥状态
sops secrets/secrets.yaml    # 编辑密文
```

- **sops 密钥**：系统开机读 `/persist/var/lib/sops-nix/key.txt`，本地编辑读 `~/.config/sops/age/keys.txt`；重装或换机前记得备份这两份 key 和 `/persist/var/lib/sbctl`。
- **TPM2 自动解锁 LUKS2**：由 Lanzaboote `measuredBoot` 自动维护 `/var/lib/systemd/pcrlock.json` 与 `/boot/loader/credentials/`；重装或首次绑定时执行：
  ```nu
  sudo systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrlock=/var/lib/systemd/pcrlock.json /dev/disk/by-partlabel/cryptroot
  ```
- **应急与恢复**：`specialisation.conservative` 切回稳定内核 + `i915`，关闭 `scx-loader` 和 `lactd`；已开启 `kernel.sysrq = 1`，极端卡死可用 `Alt+SysRq+REISUB` 安全卸载 Btrfs 重启。
- **自动清理**：`services.angrr` 定时过期 14 天未用的 `direnv` / `nix-build` GC root，配合 `programs.nh.clean`（每周清理，保留 14 天、至少 10 代）回收空间；存储去重统一交由 `beesd` 在 Btrfs 块级处理。
