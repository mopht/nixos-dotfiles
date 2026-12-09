{
  inputs,
  pkgs,
  username,
  ...
}:

{
  system.stateVersion = "26.11";
  time.timeZone = "Asia/Shanghai";

  documentation.nixos.enable = false;
  documentation.doc.enable = false;
  documentation.man.cache.enable = true;

  boot.tmp.useTmpfs = true;
  boot.tmp.tmpfsSize = "4G";
  boot.consoleLogLevel = 3;

  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.default_qdisc" = "fq";
  };

  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  nix.daemonCPUSchedPolicy = "batch";
  nix.daemonIOSchedClass = "idle";
  nix.package = pkgs.lix;

  nix.optimise = {
    automatic = true;
    dates = [ "Sun *-*-* 20:00:00" ];
  };

  programs.nh = {
    enable = true;
    flake = "/home/${username}/nixos-config";
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 14d --keep 10";
    };
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    trusted-users = [ username ];

    substituters = [ "https://nix-community.cachix.org" ];
    trusted-public-keys = [ "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=" ];
  };
  nixpkgs.config.allowUnfree = true;

  environment.localBinInPath = true;

  system.etc.overlay.enable = true;
  system.etc.overlay.mutable = false;
  services.userborn.enable = true;

  # sudo-rs 的默认认证超时本来就是 15 分钟；security.sudo.extraConfig 在 sudo-rs 下不生效
  security.sudo-rs = {
    enable = true;
    # 0.2.13 起 pwfeedback 默认打开（输密码打星号），这里关掉
    extraConfig = "Defaults !pwfeedback";
  };

  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "1G";
  };

  users.users.${username} = {
    isNormalUser = true;
    uid = 1000;
    shell = pkgs.nushell;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "render"
      "i2c"
      "ydotool"
    ];
  };
}
