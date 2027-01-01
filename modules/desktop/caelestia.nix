{ inputs, ... }:

{
  flake.modules.homeManager.caelestia =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      baseCaelestia = inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli;

      patchedPlugin = baseCaelestia.plugin.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace plugin/src/Caelestia/Services/storage.cpp \
            --replace-fail '"squashfs",' '"squashfs", "erofs",' \
            --replace-fail 'if (d.startsWith(u"zram"))' 'if (d.startsWith(u"zram") || d.startsWith(u"loop"))'
        '';
      });

      caelestiaPackage = baseCaelestia.overrideAttrs (old: {
        buildInputs = map (p: if p == baseCaelestia.plugin then patchedPlugin else p) old.buildInputs;
        passthru = (old.passthru or { }) // {
          plugin = patchedPlugin;
        };
      });

      sunsetrConfig = (pkgs.formats.toml { }).generate "sunsetr.toml" {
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
        package = caelestiaPackage;
        cli.enable = true;
        settings = {
          bar.tray.compact = true;
          bar.tray.recolour = true;
          services.clockFormat = "TwentyFourHour";
          services.weatherUnits = "Celsius";
          services.sensorUnits = "Celsius";
          services.weatherLocation = "shanwei";
          launcher.enableDangerousActions = true;
        };
      };

      home.packages = [ pkgs.sunsetr ];

      xdg.configFile = {
        "sunsetr/sunsetr.toml".source = sunsetrConfig;
        "sunsetr/geo.toml".source =
          config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets.sunsetr-geo.path;
      };

      systemd.user.services = {
        caelestia = {
          Unit = {
            StartLimitIntervalSec = 60;
            StartLimitBurst = 15;
          };
          Service = {
            RestartSec = lib.mkForce "1s";
            UnsetEnvironment = [
              "QT_QPA_PLATFORMTHEME"
              "QT_STYLE_OVERRIDE"
            ];
          };
        };

        sunsetr = {
          Unit = {
            Description = "sunsetr - Automatic blue light filter for Wayland";
            After = [ "graphical-session.target" ];
            PartOf = [ "graphical-session.target" ];
            ConditionEnvironment = "WAYLAND_DISPLAY";
            X-Restart-Triggers = [ "${sunsetrConfig}" ];
          };
          Service = {
            ExecStart = lib.getExe pkgs.sunsetr;
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
    };
}
