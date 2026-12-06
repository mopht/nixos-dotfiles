{ ... }:

{
  services.usbmuxd.enable = true;

  networking.hostName = "nixos";
  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
    settings.keyfile.path = "/var/lib/NetworkManager/system-connections";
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

  networking.nftables.enable = true;

  # 代理、TUN 网卡与 Meta 网卡的防火墙放行见 system/mihomo.nix
  networking.firewall = rec {
    enable = true;

    allowedTCPPorts = [ 53317 ]; # LocalSend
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
