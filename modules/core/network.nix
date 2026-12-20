{ config, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.network = {
    services.usbmuxd.enable = true;

    networking.hostName = username;
    networking.networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      settings.keyfile.path = "/var/lib/NetworkManager/system-connections";
    };

    # Mihomo不依赖联网完成即可启动
    systemd.services.NetworkManager-wait-online.enable = false;

    services.resolved = {
      enable = true;
      settings.Resolve.MulticastDNS = false;
    };
    networking.wireless.iwd.settings = {
      General.EnableNetworkConfiguration = false;
    };

    services.printing.enable = true;

    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    networking.nftables.enable = true;

    # BBR + fq，减少上传/下载并行时的排队延迟
    boot.kernel.sysctl = {
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.default_qdisc" = "fq";
    };

    # 代理、TUN 网卡与 Meta 网卡的防火墙放行见 modules/core/mihomo.nix
    networking.firewall = rec {
      enable = true;
      logRefusedConnections = false;

      allowedTCPPorts = [ 53317 ]; # LocalSend
      allowedUDPPorts = allowedTCPPorts;
    };

    preservation.preserveAt."/persist".directories = [
      "/var/lib/NetworkManager"
      {
        directory = "/var/lib/iwd";
        mode = "0700";
      }
      "/var/lib/cups"
      {
        directory = "/var/lib/lockdown";
        user = "usbmux";
        group = "usbmux";
        mode = "2775";
      }
      {
        directory = "/var/lib/colord";
        user = "colord";
        group = "colord";
      }
    ];
  };
}
