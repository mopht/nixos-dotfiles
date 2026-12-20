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
        # Qt6 优先 Wayland，插件缺失时回退 xcb；Qt5 的 OnlyOffice 在 nixpak.nix 单独钉回 xcb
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

      services.udisks2.enable = true;
      services.gvfs.enable = true;
      services.fwupd.enable = true;
      services.upower.enable = true;

      # SMART 告警只走 wall 的话，Hyprland 占着 VT，写了也没人看得见；
      # 改走 systembus-notify 转发成桌面通知（这个开关会顺带拉起用户级 daemon）
      services.smartd = {
        enable = true;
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

      hardware.i2c.enable = true;

      # ydotool 走 uinput；用户已在 core.nix 里加入 ydotool 组
      programs.ydotool.enable = true;
      services.udev.extraRules = ''
        SUBSYSTEM=="misc", KERNEL=="uinput", GROUP="ydotool", MODE="0660", OPTIONS+="static_node=uinput"
      '';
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
      extraOptions = [
        "-max-items"
        "200"
      ];
    };

    services.wl-clip-persist = {
      enable = true;
      clipboardType = "regular";
    };

    services.easyeffects = {
      enable = true;
      preset = "mic-denoise";
      extraPresets.mic-denoise = {
        input = {
          blocklist = [ ];
          plugins_order = [ "rnnoise#0" ];
          "rnnoise#0" = {
            bypass = false;
            enable-vad = true;
            input-gain = 0.0;
            model-name = "";
            output-gain = 0.0;
            release = 20.0;
            vad-thres = 50.0;
            wet = 0.0;
          };
        };
      };
    };

    services.udiskie = {
      enable = true;
      automount = true;
      notify = true;
      tray = "auto";
    };
  };
}
