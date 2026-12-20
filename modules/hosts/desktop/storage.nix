{ config, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.host-desktop = {
    # Btrfs 各卷都用 discard=async 实时回收，weekly fstrim 只是重复轮询
    services.fstrim.enable = false;

    services.btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [
        "/persist"
        "/home/${username}/Game"
        "/home/${username}/Music"
      ];
    };

    # Btrfs 后台块级去重：128MB 哈希表适配 512GB NVMe，限制负载避免干扰前台交互
    services.beesd.filesystems.nvme = {
      spec = "/dev/mapper/cryptroot";
      hashTableSizeMB = 128;
      verbosity = "notice";
      extraOptions = [
        "--loadavg-target"
        "2.0"
        "--thread-count"
        "2"
      ];
    };

    services.btrbk = {
      ioSchedulingClass = "idle";
      instances.btrbk = {
        onCalendar = "hourly";
        settings = {
          timestamp_format = "long";
          snapshot_preserve_min = "2h";

          volume."/btrfs/nvme" = {
            snapshot_dir = "snapshots";
            subvolume = {
              "@home".snapshot_preserve = "5h 7d 2w 2m";
              "@persist".snapshot_preserve = "7d 2w 2m";
            };
          };

          volume."/btrfs/music" = {
            snapshot_dir = "snapshots";
            subvolume = {
              music.snapshot_preserve = "2h 7d 2w 2m";
            };
          };
        };
      };
    };
  };
}
