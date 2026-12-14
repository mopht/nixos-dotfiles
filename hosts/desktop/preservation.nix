# 根目录（/）使用 tmpfs 每次重启清空，通过 preservation 仅持久化系统级状态目录；
# /home 本身在独立 Btrfs 子卷 @home 上，无需纳入白名单。
_:

{
  fileSystems."/persist".neededForBoot = true;

  preservation = {
    enable = true;
    preserveAt."/persist" = {
      directories = [
        # 早期启动（initrd / sysinit）即需就位
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        {
          directory = "/var/lib/userborn";
          inInitrd = true;
        }

        # 系统日志与 systemd 运行状态
        "/var/log"
        "/var/lib/systemd"

        # Lanzaboote Secure Boot 密钥
        "/var/lib/sbctl"

        # 网络、无线、蓝牙
        "/var/lib/NetworkManager"
        {
          directory = "/var/lib/iwd";
          mode = "0700";
        }
        {
          directory = "/var/lib/bluetooth";
          mode = "0700";
        }

        # 代理与订阅状态（/var/lib/private 同时保住 DynamicUser 目录 0700 权限与 mihomo 缓存）
        {
          directory = "/var/lib/mihomo-sub";
          mode = "0700";
        }
        {
          directory = "/var/lib/private";
          mode = "0700";
        }

        # 硬件、存储与外设状态
        "/var/lib/lact"
        "/var/lib/btrfs"
        "/var/lib/cups"
        "/var/lib/upower"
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
        {
          directory = "/var/lib/fwupd";
          user = "fwupd-refresh";
          group = "fwupd-refresh";
        }
      ];
    };
  };
}
