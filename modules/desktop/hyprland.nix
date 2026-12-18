{ config, inputs, ... }:

let
  inherit (config.meta) username;
  hypr = inputs.hyprland-dotfiles;
in
{
  flake.modules.nixos.hyprland =
    { pkgs, ... }:
    {
      environment.sessionVariables = {
        QS_ICON_THEME = "Papirus-Dark";
        NIXOS_OZONE_WL = "1";
        # Qt6 优先 Wayland，插件缺失时回退 xcb；Qt5 的 OnlyOffice 在 mime.nix 单独钉回 xcb
        QT_QPA_PLATFORM = "wayland;xcb";
      };

      programs.hyprland.enable = true;
      programs.hyprland.withUWSM = true;
      programs.dconf.enable = true;

      security.polkit.enable = true;

      xdg.portal = {
        enable = true;
        extraPortals = [
          inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
        config.hyprland = {
          default = [
            "hyprland"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        };
      };

      # greetd + keyring
      services.gnome.gnome-keyring.enable = true;
      security.pam.services.greetd.enableGnomeKeyring = true;

      services.greetd = {
        enable = true;
        settings = {
          initial_session = {
            command = "uwsm start hyprland-uwsm.desktop";
            user = username;
          };
          default_session = {
            command = "${pkgs.greetd}/bin/agreety --cmd 'uwsm start hyprland-uwsm.desktop'";
            user = "greeter";
          };
        };
      };

      # 桌面基础系统服务
      services.udisks2.enable = true;
      services.fwupd.enable = true;
      services.upower.enable = true;

      # SMART 告警只走 wall 的话，Hyprland 占着 VT，写了也没人看得见；
      # 改走 systembus-notify 转发成桌面通知（这个开关会顺带拉起用户级 daemon）
      services.smartd = {
        enable = true;
        # 每天 02:00 短检、每周六 03:00 长检，温度波动 >=4°C 或 >=45°C 记录日志、>=55°C 弹桌面告警
        defaults.monitored = "-a -o on -S on -s (S/../.././02|L/../../6/03) -W 4,45,55";
        notifications = {
          systembus-notify.enable = true;

          # wall 不能关：smartd 模块只在 mail/wall/x11 任一开启时才生成
          # `-M exec` 通知脚本，只开 systembus-notify 的话脚本压根不会被调用（上游的坑）
          wall.enable = true;
        };
      };

      services.sunshine = {
        enable = true;
        autoStart = false;
        openFirewall = true;
      };
    };

  flake.modules.homeManager.hyprland = {
    # 只软链 scheme/default.lua，保留 ~/.config/hypr/scheme/ 为可写目录，
    # 让 Caelestia 正常生成和刷新 scheme/current.lua
    xdg.configFile = {
      "hypr/hyprland.lua".source = "${hypr}/hyprland.lua";
      "hypr/variables.lua".source = "${hypr}/variables.lua";
      "hypr/hyprland".source = "${hypr}/hyprland";
      "hypr/utils".source = "${hypr}/utils";
      "hypr/scheme/default.lua".source = "${hypr}/scheme/default.lua";
    };

    services.kdeconnect = {
      enable = true;
      indicator = true;
    };

    programs.btop = {
      enable = true;
      settings = {
        color_theme = "caelestia";
        theme_background = false;
      };
    };

    services.hyprpolkitagent.enable = true;

    services.cliphist = {
      enable = true;
      allowImages = true;
    };

    services.wl-clip-persist = {
      enable = true;
      clipboardType = "regular";
    };

    services.easyeffects.enable = true;

    services.udiskie = {
      enable = true;
      automount = true;
      notify = true;
      tray = "auto";
    };
  };
}
