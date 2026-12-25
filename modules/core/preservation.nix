{ inputs, ... }:

{
  flake.modules.nixos.preservation = {
    imports = [
      inputs.preservation.nixosModules.preservation
    ];

    fileSystems."/persist".neededForBoot = true;

    # /var/lib/systemd 整体持久化，但 coredump 用 tmpfs 叠挂以排除出 @persist 与 btrbk 快照
    fileSystems."/var/lib/systemd/coredump" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [
        "mode=0755"
        "size=1G"
        "nosuid"
        "nodev"
        "noexec"
        "x-systemd.requires-mounts-for=/var/lib/systemd"
      ];
    };

    preservation = {
      enable = true;
      preserveAt."/persist" = {
        directories = [
          {
            directory = "/var/lib/nixos";
            inInitrd = true;
          }
          {
            directory = "/var/lib/userborn";
            inInitrd = true;
          }
          "/var/log"
          "/var/lib/systemd"
          "/var/lib/btrfs"
        ];
      };
    };
  };
}
