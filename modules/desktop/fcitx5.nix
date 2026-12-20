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
    { osConfig, pkgs, ... }:
    {
      programs.caelestia.userTemplates."fcitx5-theme.conf" = {
        template = ../_assets/fcitx5/caelestia-fcitx5-theme.conf;
        target = "fcitx5/themes/caelestia/theme.conf";
        targetBase = "data";
        reloadExec = "-${pkgs.systemd}/bin/busctl --user call org.fcitx.Fcitx5 /controller org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui";
      };

      systemd.user.services.fcitx5 = {
        Unit = {
          Description = "Fcitx5 input method";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };
        Service = {
          ExecStart = "${osConfig.i18n.inputMethod.package}/bin/fcitx5";
          Restart = "on-failure";
          RestartSec = 2;
        };
        Install.WantedBy = [ "graphical-session.target" ];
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
