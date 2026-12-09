{ pkgs, username, ... }:

{
  system.stateVersion = "26.11";
  time.timeZone = "Asia/Shanghai";

  documentation.nixos.enable = false;
  documentation.doc.enable = false;
  documentation.man.cache.enable = true;

  boot.tmp.useTmpfs = true;
  boot.tmp.tmpfsSize = "4G";
  boot.consoleLogLevel = 3;

  environment.localBinInPath = true;

  # 只读 /etc：需要写入的状态都挪到 /var/lib 或 /run（NetworkManager、LACT 见各自模块）
  system.etc.overlay.enable = true;
  system.etc.overlay.mutable = false;
  services.userborn.enable = true;

  services.dbus.implementation = "broker";

  # sudo-rs 的默认认证超时本来就是 15 分钟；security.sudo.extraConfig 在 sudo-rs 下不生效
  security.sudo-rs = {
    enable = true;
    # 0.2.13 起 pwfeedback 默认打开（输密码打星号），这里关掉
    extraConfig = "Defaults !pwfeedback";
  };

  # 日志与崩溃转储都限量，避免长期占满根分区
  services.journald.settings.Journal = {
    Storage = "persistent";
    SystemMaxUse = "1G";
  };

  systemd.coredump.settings.Coredump = {
    MaxUse = "1G";
    KeepFree = "2G";
  };

  systemd.oomd.enable = true;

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
