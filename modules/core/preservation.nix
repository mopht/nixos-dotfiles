{ inputs, ... }:

{
  flake.modules.nixos.preservation = {
    imports = [
      inputs.preservation.nixosModules.preservation
    ];

    fileSystems."/persist".neededForBoot = true;

    preservation = {
      enable = true;
      preserveAt."/persist" = {
        directories = [
          # 早期启动（initrd）即需就位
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

          # Lanzaboote Secure Boot 密钥与 systemd-pcrlock 测量记录
          "/var/lib/sbctl"
          "/var/lib/pcrlock.d"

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

          # 存储与外设状态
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
  };
}
