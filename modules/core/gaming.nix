_:

{
  flake.modules.nixos.gaming =
    { pkgs, ... }:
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

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        gamescopeSession = {
          enable = true;
          args = [
            "-W"
            "1920"
            "-H"
            "1080"
            "-r"
            "165"
            "--adaptive-sync"
          ];
        };
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
        # Steam 的 FHS 环境里要能直接调用 mangohud，配合启动项 `mangohud %command%`
        extraPackages = [
          pkgs.mangohud
          (pkgs.writers.writeNuBin "steamos-session-select" /* nu */ ''
            ^steam -shutdown | complete | ignore
          '')
        ];
      };
    };
}
