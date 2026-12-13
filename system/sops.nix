{
  config,
  pkgs,
  username,
  ...
}:

{
  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/var/lib/sops-nix/key.txt";

    secrets.user-passwd.neededForUsers = true;

    secrets.mihomo-subscribe = {
      owner = username;
      mode = "0400";
    };

    secrets.danmaku-filter = {
      owner = username;
      mode = "0400";
    };

    # git 提交邮箱，内容是 [user] email 片段；
    # 由 programs.git.settings.include.path 引入（见 home/apps/git.nix）
    secrets.git-email = {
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

    # 供 system/nix.nix 通过 !include 注入 GitHub API 令牌，避免匿名限流
    templates."nix-access-tokens.conf" = {
      owner = username;
      mode = "0400";
      content = ''
        access-tokens = github.com=${config.sops.placeholder.github-token}
      '';
    };
  };

  users.users.${username}.hashedPasswordFile = config.sops.secrets.user-passwd.path;

  environment.shells = [
    pkgs.nushell
    pkgs.fish
  ];
  environment.systemPackages = with pkgs; [
    sops
    age
    ssh-to-age
  ];
}
