{ config, self, ... }:

let
  inherit (config.meta) username;
in
{
  perSystem =
    { pkgs, ... }:
    {
      checks = {
        nixos = self.nixosConfigurations.${username}.config.system.build.toplevel;
        home-manager =
          self.nixosConfigurations.${username}.config.home-manager.users.${username}.home.activationPackage;

        deadnix =
          pkgs.runCommand "check-deadnix"
            {
              nativeBuildInputs = [ pkgs.deadnix ];
            }
            ''
              deadnix --fail ${self}
              touch $out
            '';

        statix =
          let
            statixConfig = pkgs.writeText "statix.toml" ''
              disabled = [ "repeated_keys" ]
            '';
          in
          pkgs.runCommand "check-statix"
            {
              nativeBuildInputs = [ pkgs.statix ];
            }
            ''
              statix check -c ${statixConfig} ${self}
              touch $out
            '';

        formatting =
          pkgs.runCommand "check-formatting"
            {
              nativeBuildInputs = [ pkgs.nixfmt ];
            }
            ''
              find ${self} -name '*.nix' -print0 | xargs -0 nixfmt --check
              touch $out
            '';
      };
    };
}
