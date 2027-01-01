{ config, inputs, ... }:

let
  inherit (config.meta) username;
  hypr = inputs.hyprland-dotfiles;
in
{
  flake.modules.nixos.hyprland =
    { pkgs, ... }:
    {
      imports = [
        inputs.silentSDDM.nixosModules.default
      ];
      environment.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        # Qt 优先 Wayland，缺失 wayland 插件时（如自带 Qt5 的应用）自动回退 xcb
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
      security.pam.services.sddm.enableGnomeKeyring = true;

      services.displayManager = {
        defaultSession = "hyprland-uwsm";
        sddm.settings.Theme = {
          CursorTheme = "Bibata-Modern-Classic";
          CursorSize = 24;
        };
      };

      environment.systemPackages = [ pkgs.bibata-cursors ];

      environment.etc."xdg/kcminputrc".text = ''
        [Libinput][1133][16505][Logitech G Pro ]
        PointerAccelerationProfile=1

        [Libinput][1133][49288][Logitech G Pro Wireless Gaming Mouse]
        PointerAccelerationProfile=1
      '';

      programs.silentSDDM = {
        enable = true;
        theme = "rei";
        profileIcons.${username} = ../_assets/sddm/avatar.jpg;
        settings = {
          General = {
            scale = 1.5;
            enable-animations = true;
          };

          LockScreen = {
            display = true;
            blur = 32;
            # input-keystroke = true;
          };
          "LockScreen.Clock" = {
            position = "center-left";
            format = "hh:mm";
            font-size = 110;
            font-weight = 800;
            color = "#cdd6f4";
          };
          "LockScreen.Date" = {
            format = "yyyy / MM / dd  dddd";
            locale = "en_US";
            font-size = 22;
            font-weight = 500;
            color = "#c3c6fb";
            margin-top = -8;
          };
          "LockScreen.Message" = {
            display = true;
            text = "Press any key to unlock";
            font-size = 12;
            color = "#bac2de";
          };

          LoginScreen.blur = 10;
          "LoginScreen.LoginArea" = {
            position = "left";
            margin = 50;
          };

          "LoginScreen.LoginArea.Avatar" = {
            # shape = "circle";
            active-size = 120;
            active-border-size = 3;
            active-border-color = "#c3c6fb";
            inactive-border-color = "#6c7086";
          };

          "LoginScreen.LoginArea.Username" = {
            font-size = 18;
            font-weight = 700;
            color = "#cdd6f4";
            margin = 12;
          };

          "LoginScreen.LoginArea.PasswordInput" = {
            width = 230;
            height = 36;
            font-size = 13;
            content-color = "#cdd6f4";
            background-color = "#11111b";
            background-opacity = 0.45;
            border-size = 2;
            border-color = "#c3c6fb";
            border-radius-left = 12;
            border-radius-right = 12;
            masked-character = "●";
          };

          "LoginScreen.LoginArea.LoginButton" = {
            background-color = "#11111b";
            background-opacity = 0.45;
            active-background-color = "#c3c6fb";
            active-background-opacity = 1.0;
            content-color = "#c3c6fb";
            active-content-color = "#11111b";
            border-size = 2;
            border-color = "#c3c6fb";
            border-radius-left = 12;
            border-radius-right = 12;
          };

          "LoginScreen.MenuArea.Popups" = {
            background-color = "#11111b";
            background-opacity = 0.85;
            active-option-background-color = "#c3c6fb";
            content-color = "#cdd6f4";
            active-content-color = "#11111b";
            border-size = 1;
            border-color = "#c3c6fb";
            font-size = 12;
          };
          "LoginScreen.MenuArea.Keyboard".display = false;
          "LoginScreen.MenuArea.Layout".display = false;

          Tooltips = {
            enable = true;
            background-color = "#11111b";
            background-opacity = 0.85;
            content-color = "#cdd6f4";
            border-radius = 8;
          };
        };
      };

      services.udisks2.enable = true;
      services.gvfs.enable = true;
      services.fwupd.enable = true;
      services.upower.enable = true;

      preservation.preserveAt."/persist".directories = [
        "/var/lib/upower"
        {
          directory = "/var/lib/fwupd";
          user = "fwupd-refresh";
          group = "fwupd-refresh";
        }
        {
          directory = "/var/lib/sddm";
          user = "sddm";
          group = "sddm";
          mode = "0750";
        }
      ];

      services.smartd = {
        enable = true;
        defaults.monitored = "-a -o on -S on -s (S/../.././02|L/../../6/03) -W 4,45,55";
        notifications = {
          systembus-notify.enable = true;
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

    services.udiskie.enable = true;
  };
}
