_:

{
  flake.modules.nixos.fcitx5 =
    { pkgs, ... }:
    {
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5.waylandFrontend = true;
        fcitx5.addons = with pkgs; [
          fcitx5-gtk
          (fcitx5-rime.override {
            rimeDataPkgs = [
              pkgs.rime-ice
            ];
          })
        ];
      };
    };

  flake.modules.homeManager.fcitx5 =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      themeStatePath = "${config.home.homeDirectory}/.local/state/caelestia/theme/fcitx5-theme.conf";
    in
    {
      home.file.".config/caelestia/templates/fcitx5-theme.conf".source =
        ../_assets/fcitx5/caelestia-fcitx5-theme.conf;

      xdg.dataFile."fcitx5/themes/caelestia/theme.conf".source =
        config.lib.file.mkOutOfStoreSymlink themeStatePath;

      systemd.user.services.fcitx5 = {
        Unit = {
          Description = "Fcitx5 input method";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };
        Service = {
          ExecStart = lib.getExe' osConfig.i18n.inputMethod.package "fcitx5";
          Restart = "on-failure";
          RestartSec = 2;
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };

      systemd.user.paths.fcitx5-theme-reload = {
        Unit.Description = "Watch Caelestia Fcitx5 theme changes";
        Path.PathChanged = themeStatePath;
        Install.WantedBy = [ "graphical-session.target" ];
      };

      systemd.user.services.fcitx5-theme-reload = {
        Unit.Description = "Reload Fcitx5 classicui after Caelestia theme update";
        Service = {
          Type = "oneshot";
          ExecStart = "-${pkgs.systemd}/bin/busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui";
        };
      };

      xdg.configFile."fcitx5/profile" = {
        source = ../_assets/fcitx5/profile;
        force = true;
      };

      xdg.configFile."fcitx5/conf/classicui.conf" = {
        force = true;
        text = ''
          Font="Maple Mono NF CN 11"
          MenuFont="Maple Mono NF CN 11"
          TrayFont="Maple Mono NF CN ExtraBold Extra-Bold 10"
          Theme=caelestia
          DarkTheme=caelestia
          UseDarkTheme=True
          EnableFractionalScale=False
        '';
      };

      xdg.dataFile."fcitx5/rime/default.custom.yaml" = {
        source = ../_assets/fcitx5/default.custom.yaml;
        force = true;
      };
    };
}
