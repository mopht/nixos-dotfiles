{ config, inputs, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.host-desktop =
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
      imports = [
        inputs.disko.nixosModules.disko
      ];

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
    };
}
