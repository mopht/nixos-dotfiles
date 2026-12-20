{ config, inputs, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.sops =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.sops-nix.nixosModules.sops
      ];

      sops = {
        defaultSopsFile = ../../secrets/secrets.yaml;
        defaultSopsFormat = "yaml";
        age.keyFile = "/persist/var/lib/sops-nix/key.txt";

        secrets.user-passwd.neededForUsers = true;

        secrets.mihomo-subscribe = {
          owner = username;
          mode = "0400";
        };

        secrets.danmaku-filter = {
          owner = username;
          mode = "0400";
        };

        secrets.myemail = {
          owner = username;
          mode = "0400";
        };

        secrets.github-token = {
          owner = username;
          mode = "0400";
        };

        secrets.sunsetr-geo = {
          owner = username;
          mode = "0400";
        };

        templates."nix-access-tokens.conf" = {
          owner = username;
          mode = "0400";
          content = ''
            access-tokens = github.com=${config.sops.placeholder.github-token}
          '';
        };

        templates."user-email.toml" = {
          owner = username;
          mode = "0400";
          content = ''
            [user]
            email = "${config.sops.placeholder.myemail}"
          '';
        };
      };

      users.users.${username}.hashedPasswordFile = config.sops.secrets.user-passwd.path;

      environment.systemPackages = with pkgs; [
        sops
        age
        ssh-to-age
      ];
    };
}
