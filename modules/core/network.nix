{ config, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.network = {
    services.usbmuxd.enable = true;

    # 主机名与用户名一致：nh / nixos-rebuild 默认拿本机 hostname 去 nixosConfigurations
    # 里挑配置，flake 的输出名也从 username 生成，两边必须同名
    networking.hostName = username;
    networking.networkmanager = {
      enable = true;
      wifi.backend = "iwd";
      settings.keyfile.path = "/var/lib/NetworkManager/system-connections";
    };

    # 不让 wait-online 阻塞开机进桌面(Mihomo 不依赖联网完成即可启动)
    systemd.services.NetworkManager-wait-online.enable = false;

    # mDNS 只留给 avahi(nss-mdns): resolved 再开一份会跟 avahi 抢主机名，
    # 日志里会一路退化成 <hostname>-2.local / -3.local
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

    # 拥塞控制：BBR + fq，减少上传/下载并行时的排队延迟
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

      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = allowedTCPPortRanges;
    };
  };
}
