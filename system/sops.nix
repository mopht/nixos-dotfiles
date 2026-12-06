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
    # 由 programs.git.settings.include.path 引入（见 home/shell/default.nix）
    secrets.git-email = {
      owner = username;
      mode = "0400";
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
