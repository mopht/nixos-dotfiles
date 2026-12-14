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

  btrfsNofail = btrfsOpts ++ [ "nofail" ];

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
        "@nix" = {
          mountpoint = "/nix";
          mountOptions = btrfsOpts;
        };

        "@persist" = {
          mountpoint = "/persist";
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

        # 不参与 /home 的 hourly 快照：应用数据集中在 @var
        "@var" = {
          mountpoint = "/home/${username}/.var";
          mountOptions = btrfsNofail;
        };

        # Atuin 历史数据库单独成卷，避免 /home 快照复制
        "@atuin" = {
          mountpoint = "/home/${username}/.local/share/atuin";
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
  disko.devices.nodev."/" = {
    fsType = "tmpfs";
    mountOptions = [
      "defaults"
      "size=4G"
      "mode=755"
    ];
  };

  disko.devices.disk.nvme0 = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-ZHITAI_PC005_Active_512GB_ZTA1512JA2330609FE";

    content = {
      type = "gpt";
      partitions = {
        ESP = esp;
        inherit root;
      };
    };
  };

  disko.devices.disk.sda = {
    type = "disk";
    device = "/dev/disk/by-id/ata-KINGSTON_SA400S37240G_50026B7705266";

    content = {
      type = "gpt";
      partitions = {
        Game = game;
        Music = music;
      };
    };
  };
}
