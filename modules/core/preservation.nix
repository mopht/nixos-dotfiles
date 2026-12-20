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
