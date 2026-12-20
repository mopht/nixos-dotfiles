{ inputs, ... }:

{
  flake.modules.homeManager.nixpak =
    { lib, pkgs, ... }:
    let
      mkNixPak = inputs.nixpak.lib.nixpak {
        inherit lib pkgs;
      };

      baseGuiModule =
        { config, sloth, ... }:
        {
          etc.sslCertificates.enable = true;
          locale.enable = true;
          timeZone.enable = true;

          gpu = {
            enable = true;
            provider = "nixos";
          };

          fonts = {
            enable = true;
            fonts = with pkgs; [
              eb-garamond
              noto-fonts
              noto-fonts-cjk-sans
              noto-fonts-cjk-serif
              noto-fonts-color-emoji
              maple-mono.NF-CN
            ];
          };

          dbus = {
            enable = true;
            policies = {
              "${config.flatpak.appId}" = "own";
              "${config.flatpak.appId}.*" = "own";
              "org.freedesktop.DBus" = "talk";
              "org.freedesktop.portal.*" = "talk";
              "org.freedesktop.Notifications" = "talk";
              "org.kde.StatusNotifierWatcher" = "talk";
              "ca.desrt.dconf" = "talk";
            };
          };

          bubblewrap = {
            network = true;
            dieWithParent = true;

            sockets = {
              wayland = true;
              pipewire = true;
              pulse = true;
            };

            # 开了 sockets.x11 时 bwrap 挂载 /tmp/.X11-unix 会顺带建出可写 /tmp；
            # 若再加 --tmpfs /tmp，NixPak 会把它排在后面把 X11 socket 覆盖清空
            tmpfs = lib.optionals (!config.bubblewrap.sockets.x11) [ "/tmp" ];

            bind = {
              rw = [
                # 将 ~/.config、~/.cache、~/.local/share 隔离到 ~/.var/app/<appId> 下
                [
                  (sloth.mkdir sloth.appConfigDir)
                  sloth.xdgConfigHome
                ]
                [
                  (sloth.mkdir sloth.appCacheDir)
                  sloth.xdgCacheHome
                ]
                [
                  (sloth.mkdir sloth.appDataDir)
                  sloth.xdgDataHome
                ]
                (sloth.concat' sloth.runtimeDir "/dconf")
                [
                  (sloth.concat' sloth.runtimeDir "/doc/by-app/${config.flatpak.appId}")
                  (sloth.concat' sloth.runtimeDir "/doc")
                ]
              ];

              ro = [
                [
                  "${pkgs.bash}/bin/sh"
                  "/bin/sh"
                ]
                (sloth.concat' sloth.xdgConfigHome "/gtk-3.0")
                (sloth.concat' sloth.xdgConfigHome "/gtk-4.0")
                (sloth.concat' sloth.xdgConfigHome "/fontconfig")
                (sloth.concat' sloth.xdgConfigHome "/dconf")
              ];
            };

            env = {
              FONTCONFIG_FILE = "/etc/fonts/fonts.conf";
              XCURSOR_PATH = "${pkgs.bibata-cursors}/share/icons";
            };
          };
        };

      wrapDesktopApp =
        {
          name,
          pkg,
          binName,
          desktopFile,
          targetBin ? "${pkg}/bin/${binName}",
          wrapperArgs ? [ ],
        }:
        pkgs.runCommandLocal name
          {
            nativeBuildInputs = [ pkgs.makeWrapper ];
            inherit (pkg) meta;
          }
          ''
            mkdir -p "$out/bin" "$out/share/applications"
            ln -s "${pkg}/share/icons" "$out/share/icons"
            cp --no-preserve=mode "${pkg}/share/applications/${desktopFile}" "$out/share/applications/${desktopFile}"
            makeWrapper ${lib.escapeShellArg targetBin} "$out/bin/${binName}" \
              ${lib.escapeShellArgs wrapperArgs}
          '';

      mkGuiSandbox =
        appModule:
        (mkNixPak {
          config = {
            imports = [
              baseGuiModule
              appModule
            ];
          };
        }).config.env;

      # QQ 原生模块 wrapper.node 复制时无条件调用 XOpenDisplay(NULL)，用隔离 Xvfb 兜底
      qqWithXvfb = wrapDesktopApp {
        name = "qq-xvfb-${pkgs.qq.version}";
        pkg = pkgs.qq;
        binName = "qq";
        desktopFile = "qq.desktop";
        targetBin = "${pkgs.xvfb-run}/bin/xvfb-run";
        wrapperArgs = [
          "--unset"
          "DISPLAY"
          "--add-flags"
          "-d"
          "--add-flags"
          "-w"
          "--add-flags"
          "0"
          "--add-flags"
          "${pkgs.qq}/bin/qq"
        ];
      };

      # 屏蔽宿主机 XWayland 与外部 Qt 插件路径，避免与微信内嵌 Qt 6.6 冲突
      wechatWrapped = wrapDesktopApp {
        name = "wechat-wayland-${pkgs.wechat.version}";
        pkg = pkgs.wechat;
        binName = "wechat";
        desktopFile = "wechat.desktop";
        wrapperArgs = [
          "--unset"
          "DISPLAY"
          "--unset"
          "QT_PLUGIN_PATH"
          "--unset"
          "QML2_IMPORT_PATH"
          "--unset"
          "QT_QPA_PLATFORMTHEME"
        ];
      };

      sandboxedApps = [
        {
          app = {
            package = qqWithXvfb;
            binPath = "bin/qq";
          };

          flatpak = {
            appId = "com.nixpak.QQ";
            desktopFile = "qq.desktop";
          };
        }

        (
          { sloth, ... }:
          {
            app = {
              package = wechatWrapped;
              binPath = "bin/wechat";
            };

            flatpak = {
              appId = "com.nixpak.WeChat";
              desktopFile = "wechat.desktop";
            };

            dbus.policies = {
              # Qt StatusNotifierItem 托盘需要认领 org.kde.StatusNotifierItem-<pid>-1
              "org.kde.*" = "own";
              "org.freedesktop.FileManager1" = "talk";
            };

            bubblewrap = {
              shareUts = true;
              bind = {
                rw =
                  let
                    xwechatFilesDir = sloth.mkdir (sloth.concat' sloth.appDir "/xwechat_files");
                  in
                  [
                    [
                      (sloth.mkdir (sloth.concat' sloth.appDir "/.xwechat"))
                      (sloth.concat' sloth.homeDir "/.xwechat")
                    ]
                    # 同时绑定 ~/xwechat_files 与 ~/Documents/xwechat_files，兼容默认路径与 Flatpak 迁移数据
                    [
                      xwechatFilesDir
                      (sloth.concat' sloth.homeDir "/xwechat_files")
                    ]
                    [
                      xwechatFilesDir
                      (sloth.concat' sloth.xdgDocumentsDir "/xwechat_files")
                    ]
                    sloth.xdgDownloadDir
                  ];

                # 微信会读取 machine-id、os-release、网卡 MAC、DMI 与 lsblk（依赖 /run/udev）序列号做设备指纹；
                # 缺了这些只读标识会退化成残缺设备号，触发风控、反复手机确认且不给自动登录。
                ro = [
                  "/etc/machine-id"
                  [
                    "/etc/machine-id"
                    "/var/lib/dbus/machine-id"
                  ]
                  [
                    "/etc/machine-id"
                    "/usr/local/var/lib/dbus/machine-id"
                  ]
                  "/etc/os-release"
                  [
                    "/etc/os-release"
                    "/usr/lib/os-release"
                  ]
                  "/etc/hostname"
                  "/run/udev"
                  "/sys/class/net"
                  "/sys/devices/virtual/net"
                  "/sys/class/dmi"
                  "/sys/devices/virtual/dmi"
                  "/sys/block"
                  "/sys/class/block"
                  "/sys/dev/block"
                  "/sys/devices/virtual/block"
                  "/sys/devices/system/cpu"
                ];
              };
            };
          }
        )

        (
          { sloth, ... }:
          {
            app = {
              package = pkgs.onlyoffice-desktopeditors;
              binPath = "bin/onlyoffice-desktopeditors";
            };

            flatpak = {
              appId = "com.nixpak.OnlyOffice";
              desktopFile = "onlyoffice-desktopeditors.desktop";
            };

            # OnlyOffice 自带 Qt5 + CEF，走 XWayland（xcb）；需要共享 IPC（X11 MIT-SHM）
            # 并通过 bind.dev 挂载 /dev/shm（NixPak 会把 --dev /dev 排在 --tmpfs 后面，用 tmpfs 会被覆盖）
            bubblewrap = {
              sockets.x11 = true;
              shareIpc = true;
              env.QT_QPA_PLATFORM = "xcb";
              bind = {
                dev = [ "/dev/shm" ];
                rw = [
                  sloth.xdgDocumentsDir
                  sloth.xdgDownloadDir
                  sloth.xdgDesktopDir
                ];
              };
            };
          }
        )

        {
          app = {
            package = pkgs.teamspeak6-client;
            binPath = "bin/TeamSpeak";
          };

          flatpak = {
            appId = "com.nixpak.TeamSpeak";
            desktopFile = "TeamSpeak.desktop";
          };

          # teamspeak6-client 的包装脚本没注入 GTK/GSettings schema，沙盒内缺 XDG_DATA_DIRS 会直接触发 GLib-GIO 崩溃
          bubblewrap = {
            sockets.x11 = true;
            tmpfs = [ "/dev/shm" ];
            bind.ro = [ "/sys/devices/system/cpu" ];
            env.XDG_DATA_DIRS = lib.concatStringsSep ":" [
              "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
              "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
            ];
          };
        }
      ];
    in
    {
      home.packages = map mkGuiSandbox sandboxedApps;
    };
}
