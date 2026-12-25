{ config, inputs, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.sops =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      userSecret = {
        owner = username;
        mode = "0400";
      };
    in
    {
      imports = [
        inputs.sops-nix.nixosModules.sops
      ];

      sops = {
        defaultSopsFile = ../../secrets/secrets.yaml;
        age.keyFile = "/persist/var/lib/sops-nix/key.txt";

        secrets =
          lib.genAttrs [
            "mihomo-subscribe"
            "mihomo-secret"
            "danmaku-filter"
            "myemail"
            "github-token"
            "sunsetr-geo"
          ] (_: userSecret)
          // {
            user-passwd.neededForUsers = true;
            # mihomo-secret.neededForUsers = true;
          };

        templates = {
          "nix-access-tokens.conf" = userSecret // {
            content = ''
              access-tokens = github.com=${config.sops.placeholder.github-token}
            '';
          };

          "user-email.toml" = userSecret // {
            content = ''
              [user]
              email = "${config.sops.placeholder.myemail}"
            '';
          };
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
