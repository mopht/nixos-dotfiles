{ ... }:

{
  services.usbmuxd.enable = true;

  networking.hostName = "nixos";
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
    settings.keyfile.path = "/var/lib/NetworkManager/system-connections";
  };

  programs.clash-verge = {
    serviceMode = true;
    tunMode = true;
    enable = true;
  };

  services.resolved.enable = true;
  networking.wireless.iwd.settings = {
    General.EnableNetworkConfiguration = false;
  };

  services.printing = {
    enable = true;
    drivers = [ ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  environment.etc."avahi/services/.keep".text = "";

  networking.firewall = rec {
    enable = true;

    allowedTCPPorts = [
      53317
      25565
    ];
    allowedUDPPorts = allowedTCPPorts;

    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
    allowedUDPPortRanges = allowedTCPPortRanges;
  };
}
