{ config, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.core =
    { pkgs, ... }:
    {
      system.stateVersion = "26.11";
      time.timeZone = "Asia/Shanghai";

      services.ntpd-rs = {
        enable = true;
        useNetworkingTimeServers = false;
        settings.source = [
          {
            mode = "nts";
            address = "time.cloudflare.com";
          }
          {
            mode = "server";
            address = "ntp.aliyun.com";
          }
          {
            mode = "server";
            address = "time1.cloud.tencent.com";
          }
          {
            mode = "pool";
            address = "cn.pool.ntp.org";
          }
        ];
      };

      documentation.nixos.enable = false;
      documentation.doc.enable = false;
      documentation.man.cache.enable = true;

      boot.tmp.useTmpfs = true;
      boot.tmp.tmpfsSize = "50%";
      boot.consoleLogLevel = 3;

      environment.localBinInPath = true;

      services.userborn.enable = true;
      system.etc.overlay.enable = true;
      system.nixos-init.enable = true;

      services.dbus.implementation = "broker";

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

      systemd.settings.Manager.DefaultTimeoutStopSec = "15s";

      systemd.oomd = {
        enable = true;
        enableUserSlices = true;
        enableSystemSlice = true;
      };

      environment.shells = [ pkgs.nushell ];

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
    };
}
