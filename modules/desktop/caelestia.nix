{ inputs, ... }:

{
  flake.modules.homeManager.caelestia =
    {
      config,
      osConfig,
      pkgs,
      ...
    }:
    let
      tomlFormat = pkgs.formats.toml { };

      sunsetrConfig = tomlFormat.generate "sunsetr.toml" {
        backend = "hyprland";
        transition_mode = "geo";
        smoothing = true;
        day_temp = 6500;
        night_temp = 3500;
        day_gamma = 100;
        night_gamma = 100;
        update_interval = 30;
      };
    in
    {
      imports = [
        inputs.caelestia-shell.homeManagerModules.default
      ];

      programs.caelestia = {
        enable = true;
        cli.enable = true;
        settings = {
          bar.tray.compact = true;
          bar.tray.recolour = true;
          services.clockFormat = "TwentyFourHour";
          services.weatherUnits = "Celsius";
          services.sensorUnits = "Celsius";
          services.weatherLocation = "shanwei";
          launcher.enableDangerousActions = true;
          paths.wallpaperDir = "~/Pictures/Wallpapers";
        };
      };

      home.packages = [ pkgs.sunsetr ];

      xdg.configFile = {
        "sunsetr/sunsetr.toml".source = sunsetrConfig;
        "sunsetr/geo.toml".source =
          config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets.sunsetr-geo.path;
      };

      systemd.user.services.sunsetr = {
        Unit = {
          Description = "sunsetr - Automatic blue light filter for Wayland";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
          X-Restart-Triggers = [
            "${sunsetrConfig}"
          ];
        };

        Service = {
          ExecStart = "${pkgs.sunsetr}/bin/sunsetr";
          Restart = "on-failure";
          RestartSec = 5;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
