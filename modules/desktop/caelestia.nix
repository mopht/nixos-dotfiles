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

      baseCaelestia = inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli;

      # 过滤掉 system.etc.overlay 挂载的 erofs/loop0，避免 Storage 模块默认选中 loop0 并拉偏占用率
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
          paths.wallpaperDir = "~/Pictures/Wallpapers";
        };
      };

      home.packages = [ pkgs.sunsetr ];

      xdg.configFile = {
        "sunsetr/sunsetr.toml".source = sunsetrConfig;
        "sunsetr/geo.toml".source =
          config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets.sunsetr-geo.path;
      };

      systemd.user.services.caelestia-autolock = {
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
          ExecStart = "${
            pkgs.writeShellApplication {
              name = "caelestia-autolock";
              runtimeInputs = [
                config.programs.caelestia.cli.package
                pkgs.coreutils
              ];
              text = ''
                # 同一登录会话只锁一次，避免 nh os switch 重载用户服务时误锁屏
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
            }
          }/bin/caelestia-autolock";
        };

        Install.WantedBy = [ "graphical-session.target" ];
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
