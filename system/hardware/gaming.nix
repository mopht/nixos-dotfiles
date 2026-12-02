{ pkgs, ... }:

{
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;
  programs.gamescope.capSysNice = true;

  hardware.steam-hardware.enable = true;

  systemd.coredump.settings.Coredump = {
    MaxUse = "1G";
    KeepFree = "2G";
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    gamescopeSession.enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
  };
}
