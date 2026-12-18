{ config, self, ... }:

let
  inherit (config.meta) username;
in
{
  perSystem = _: {
    checks = {
      nixos = self.nixosConfigurations.${username}.config.system.build.toplevel;
      home-manager =
        self.nixosConfigurations.${username}.config.home-manager.users.${username}.home.activationPackage;
    };
  };
}
