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
        QS_ICON_THEME = "Papirus-Dark";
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
        profileIcons.${username} = ../_assets/sddm/avatar.jpg;
        settings.General.scale = 1.25;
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
