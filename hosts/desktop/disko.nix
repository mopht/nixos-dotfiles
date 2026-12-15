# 声明式分区（disko）：仅管理 nvme0（ESP + LUKS2 加密 Btrfs 根分区）。
# sda（Game / Music）暂不交由 disko 管理，由 hosts/desktop/mounts.nix 直接按 PARTLABEL 挂载，
# 避免重装执行 disko 时误格式化 sda。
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
        "fmask=0077"
        "dmask=0077"
      ];
    };
  };

  root = {
    size = "100%";
    label = "cryptroot";

    content = {
      type = "luks";
      name = "cryptroot";
      settings = {
        allowDiscards = true;
        bypassWorkqueues = true;
      };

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

          # Snapper 的 /home 快照子卷（嵌套在 @home 下，随 /home 一起挂载，不重复生成挂载点）
          "@home/.snapshots" = { };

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
  };
in
{
  disko.devices.nodev."/" = {
    fsType = "tmpfs";
    mountOptions = [
      "defaults"
      "size=8G"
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
}
