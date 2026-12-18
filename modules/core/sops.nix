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
        # 直接从 /persist 读取密钥，避免 preservation 挂载前 neededForUsers 阶段竞态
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

        # sunsetr 经纬度（geo.toml），由 ~/.config/sunsetr/geo.toml 软链指向
        secrets.sunsetr-geo = {
          owner = username;
          mode = "0400";
        };

        # 供 nix.nix 通过 !include 注入 GitHub API 令牌，避免匿名限流
        templates."nix-access-tokens.conf" = {
          owner = username;
          mode = "0400";
          content = ''
            access-tokens = github.com=${config.sops.placeholder.github-token}
          '';
        };

        # 供 git.nix 同时给 Git（include.path）与 Jujutsu（conf.d/email.toml）引入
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
