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
      tomlFormat = pkgs.formats.toml { };
      templates = config.programs.caelestia.userTemplates;
      stateDir = "${config.home.homeDirectory}/.local/state/caelestia/theme";

      baseCaelestia = inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli;

      patchedPlugin = baseCaelestia.plugin.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace plugin/src/Caelestia/Services/storage.cpp \
            --replace-fail '"squashfs",' '"squashfs", "erofs",' \
            --replace-fail 'if (d.startsWith(u"zram"_s))' 'if (d.startsWith(u"zram"_s) || d.startsWith(u"loop"_s))'
        '';
      });

      caelestiaPackage = baseCaelestia.overrideAttrs (old: {
        buildInputs = map (p: if p == baseCaelestia.plugin then patchedPlugin else p) old.buildInputs;
        passthru = (old.passthru or { }) // {
          plugin = patchedPlugin;
        };
      });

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

      autolockScript = pkgs.writeShellApplication {
        name = "caelestia-autolock";
        runtimeInputs = [
          config.programs.caelestia.cli.package
          pkgs.coreutils
        ];
        text = ''
          stamp="''${XDG_RUNTIME_DIR:-/tmp}/caelestia-autolocked"
          [ -e "$stamp" ] && exit 0

          for _ in $(seq 1 25); do
            if caelestia shell lock lock 2>/dev/null; then
              : > "$stamp"
              exit 0
            fi
            sleep 0.2
          done
        '';
      };

      templateSubmodule = lib.types.submodule {
        options = {
          template = lib.mkOption { type = lib.types.path; };
          target = lib.mkOption { type = lib.types.str; };
          targetBase = lib.mkOption {
            type = lib.types.enum [
              "config"
              "data"
            ];
            default = "config";
          };
          ensureEmpty = lib.mkOption {
            type = lib.types.bool;
            default = false;
          };
          reloadExec = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };
        };
      };

      reloadTemplates = lib.filterAttrs (_: t: t.reloadExec != null) templates;

      mkSymlinks =
        base:
        lib.mapAttrs' (
          name: t:
          lib.nameValuePair t.target {
            source = config.lib.file.mkOutOfStoreSymlink "${stateDir}/${name}";
          }
        ) (lib.filterAttrs (_: t: t.targetBase == base) templates);

      reloadServices = lib.mapAttrs' (
        name: t:
        lib.nameValuePair "caelestia-reload-${name}" {
          Unit.Description = "Reload ${name} after Caelestia theme update";
          Service = {
            Type = "oneshot";
            ExecStart = t.reloadExec;
          };
        }
      ) reloadTemplates;
    in
    {
      imports = [
        inputs.caelestia-shell.homeManagerModules.default
      ];

      options.programs.caelestia.userTemplates = lib.mkOption {
        type = lib.types.attrsOf templateSubmodule;
        default = { };
      };

      config = {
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
            paths.wallpaperDir = "~/Pictures/Wallpapers";
          };
        };

        home.file = lib.mapAttrs' (
          name: t: lib.nameValuePair ".config/caelestia/templates/${name}" { source = t.template; }
        ) templates;

        xdg.configFile = {
          "sunsetr/sunsetr.toml".source = sunsetrConfig;
          "sunsetr/geo.toml".source =
            config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets.sunsetr-geo.path;
        }
        // mkSymlinks "config";

        xdg.dataFile = mkSymlinks "data";

        home.activation = lib.mapAttrs' (
          name: _:
          lib.nameValuePair "caelestia-template-${name}" (
            lib.hm.dag.entryAfter [ "linkGeneration" ] ''
              target="${stateDir}/${name}"
              if [ ! -e "$target" ]; then
                mkdir -p "$(dirname "$target")"
                : > "$target"
              fi
            ''
          )
        ) (lib.filterAttrs (_: t: t.ensureEmpty) templates);

        home.packages = [ pkgs.sunsetr ];

        systemd.user.paths = lib.mapAttrs' (
          name: _:
          lib.nameValuePair "caelestia-reload-${name}" {
            Unit.Description = "Watch Caelestia theme changes for ${name}";
            Path.PathChanged = "${stateDir}/${name}";
            Install.WantedBy = [ "graphical-session.target" ];
          }
        ) reloadTemplates;

        systemd.user.services = {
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
              ExecStart = "${autolockScript}/bin/caelestia-autolock";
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
              ExecStart = "${pkgs.sunsetr}/bin/sunsetr";
              Restart = "on-failure";
              RestartSec = 5;
            };
            Install.WantedBy = [ "graphical-session.target" ];
          };
        }
        // reloadServices;
      };
    };
}
