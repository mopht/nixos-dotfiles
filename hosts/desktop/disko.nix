# 声明式分区（disko）。设备与 PARTUUID 与当前安装一致：
# 切换到这份配置不会重新分区，只是由 disko 生成 fileSystems；
# 真正装机/重装时才执行 disko（会 destroy + format）。
#
# 为什么显式写 uuid：disko 在分区没有 uuid 时默认用
# /dev/disk/by-partlabel/<label>，而现有分区基本没有 PARTLABEL。
# 也可以改用 label（需要先用 sgdisk 给现有分区补名字），见提交说明。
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
