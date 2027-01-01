_:

{
  flake.modules.nixos.gaming =
    { lib, pkgs, ... }:
    let
      steamosSessionSelect = pkgs.writers.writeNuBin "steamos-session-select" /* nu */ ''
        def main [..._args] {
          "" | save --force ($env.XDG_RUNTIME_DIR | path join "steam-return-to-desktop")
          ^${pkgs.procps}/bin/pkill -TERM -x gamescope | complete | ignore
        }
      '';

      steamGamescope = pkgs.writers.writeNuBin "steam-gamescope" /* nu */ ''
        let flag = ($env.XDG_RUNTIME_DIR | path join "steam-return-to-desktop")
        rm --force $flag
        try {
          ^gamescope --steam -w 1920 -h 1080 -W 1920 -H 1080 -r 165 --adaptive-sync -- steam -steamos3 -gamepadui -pipewire-dmabuf
        }
        if ($flag | path exists) {
          rm --force $flag
          exec ${pkgs.uwsm}/bin/uwsm start -e -D Hyprland hyprland.desktop
        }
      '';

      steamSession =
        (pkgs.writeTextDir "share/wayland-sessions/steam.desktop" ''
          [Desktop Entry]
          Name=Steam
          Comment=Steam Big Picture (Gamescope)
          Exec=${lib.getExe steamGamescope}
          Type=Application
        '').overrideAttrs
          {
            passthru.providedSessions = [ "steam" ];
          };
    in
    {
      boot.kernelModules = [ "ntsync" ];

      programs.gamescope.enable = true;
      programs.gamescope.capSysNice = true;
      programs.gamemode = {
        enable = true;
        settings.general = {
          renice = 10;
          inhibit_screensaver = 1;
        };
      };

      hardware.steam-hardware.enable = true;

      environment.sessionVariables = {
        PROTONPATH = "${pkgs.proton-ge-bin.steamcompattool}";
        UMU_RUNTIME_UPDATE = "0";
        WINEPREFIX = "$HOME/.var/umu/default";
      };

      services.displayManager.sessionPackages = [ steamSession ];
      environment.systemPackages = [ steamosSessionSelect ];

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
        # Steam 的 FHS 环境里要能直接调用 mangohud，配合启动项 `mangohud %command%`
        extraPackages = [
          pkgs.mangohud
          steamosSessionSelect
        ];
      };
    };
}
