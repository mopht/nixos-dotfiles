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
