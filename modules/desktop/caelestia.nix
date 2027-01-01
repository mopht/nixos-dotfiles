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

      autolockScript = pkgs.writers.writeNuBin "caelestia-autolock" /* nu */ ''
        let stamp = ($env.XDG_RUNTIME_DIR? | default "/tmp" | path join "caelestia-autolocked")
        if ($stamp | path exists) { exit 0 }

        generate { |s|
          sleep 500ms
          let pid = (^${pkgs.systemd}/bin/systemctl --user show -p MainPID --value caelestia.service | str trim)
          let stable = if ($pid | is-not-empty) and ($pid != "0") and ($pid == $s.pid) { $s.stable + 1 } else { 0 }
          { out: $stable, next: { pid: $pid, stable: $stable } }
        } { pid: "", stable: 0 }
        | take 40
        | where { $in >= 6 }
        | any { (^${lib.getExe config.programs.caelestia.cli.package} shell ipc lock lock | complete).exit_code == 0 }
        | if $in { "" | save --force $stamp }
      '';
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
        caelestia.Service.RestartSec = lib.mkForce "1s";

        caelestia-autolock = {
          Unit = {
            Description = "Lock screen after Caelestia Shell starts";
            After = [
              "graphical-session.target"
              "caelestia.service"
            ];
            PartOf = [ "graphical-session.target" ];
            ConditionEnvironment = "WAYLAND_DISPLAY";
            X-RestartIfChanged = false;
          };
          Service = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = lib.getExe autolockScript;
          };
          Install.WantedBy = [ "graphical-session.target" ];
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
