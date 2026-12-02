# 声明式分区（disko）。设备与当前安装一致，切换配置不会重新分区，
# 只是由 disko 生成 fileSystems；真正装机/重装时才执行 disko（会 destroy + format）。
#
# 设备路径用 /dev/disk/by-partlabel/<label>，所以每个分区都声明了 label
# （ESP/root/Game/Music），现有分区也已经用 sgdisk -c 打过同名标签。
# 换盘时保持 label 与实际 PARTLABEL 一致即可；想固定 UUID 也可以把 label
# 换成 uuid = "<PARTUUID>"。
{ username, ... }:

let
  btrfsOpts = [
    "compress=zstd"
    "noatime"
    "discard=async"
  ];

  btrfsNofail = [
    "compress=zstd"
    "nofail"
    "noatime"
    "discard=async"
  ];

  esp = {
    size = "612M";
    type = "EF00";
    label = "ESP";

    content = {
      type = "filesystem";
      format = "vfat";
      mountpoint = "/boot";
      mountOptions = [
        "fmask=0022"
        "dmask=0022"
      ];
    };
  };

  root = {
    size = "100%";
    label = "root";

    content = {
      type = "btrfs";
      extraArgs = [ "-f" ];

      subvolumes = {
        "@" = {
          mountpoint = "/";
          mountOptions = btrfsOpts;
        };

        "@home" = {
          mountpoint = "/home";
          mountOptions = btrfsOpts;
        };

        "@cache" = {
          mountpoint = "/home/${username}/.cache";
          mountOptions = btrfsNofail;
        };

        # 不参与 /home 的 hourly 快照：应用数据/运行时体积大且频繁变化
        "@steam" = {
          mountpoint = "/home/${username}/.local/share/Steam";
          mountOptions = btrfsNofail;
        };

        "@flatpak" = {
          mountpoint = "/home/${username}/.local/share/flatpak";
          mountOptions = btrfsNofail;
        };

        "@var" = {
          mountpoint = "/home/${username}/.var";
          mountOptions = btrfsNofail;
        };

        "@qq" = {
          mountpoint = "/home/${username}/.config/QQ";
          mountOptions = btrfsNofail;
        };
      };
    };
  };

  game = {
    size = "160G";
    label = "Game";

    content = {
      type = "btrfs";
      extraArgs = [ "-f" ];
      mountpoint = "/home/${username}/Game";
      mountOptions = [
        "compress=zstd:1"
        "nofail"
        "noatime"
        "discard=async"
      ];
    };
  };

  music = {
    size = "100%";
    label = "Music";

    content = {
      type = "btrfs";

      subvolumes.music = {
        mountpoint = "/home/${username}/Music";
        mountOptions = btrfsNofail;
      };
    };
  };
in
{
  disko.devices.disk.nvme0 = {
    type = "disk";
    device = "/dev/nvme0n1";

    content = {
      type = "gpt";
      partitions = {
        ESP = esp;
        root = root;
      };
    };
  };

  disko.devices.disk.sda = {
    type = "disk";
    device = "/dev/sda";

    content = {
      type = "gpt";
      partitions = {
        Game = game;
        Music = music;
      };
    };
  };
}
