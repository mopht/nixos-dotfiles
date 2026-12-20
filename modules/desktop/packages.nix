_:

{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    {
      programs.sioyek = {
        enable = true;
        config = {
          default_dark_mode = "1";
          should_launch_new_window = "1";
          ui_font = "EB Garamond";
          font_size = "16";
        };
      };

      systemd.user.services.trash-empty = {
        Unit.Description = "Empty trash items older than 30 days";
        Service = {
          Type = "oneshot";
          ExecStart = "${pkgs.trashy}/bin/trash empty --before 30d --force";
        };
      };

      systemd.user.timers.trash-empty = {
        Unit.Description = "Daily trash cleanup (30 days retention)";
        Timer = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "15m";
        };
        Install.WantedBy = [ "timers.target" ];
      };

      home.packages = with pkgs; [
        # 输入法与通信
        qt6Packages.fcitx5-configtool
        telegram-desktop
        localsend

        # 下载与游戏
        qbittorrent
        prismlauncher
        umu-launcher
        goverlay
        (retroarch.withCores (
          cores: with cores; [
            fbneo
            mame
          ]
        ))

        # 文档与图像
        apostrophe
        onlyoffice-desktopeditors
        upscayl

        # 桌面与系统
        mission-center
        pwvucontrol
        bitwarden-desktop
        deepseek-harness
        antigravity-cli

        # 开发
        cargo
        lazyjj

        # 媒体工具
        ffmpeg
        mutagen
        yt-dlp

        # 文件与文本
        ripgrep
        fd
        fzf
        jq
        yq
        ouch
        _7zz-rar
        file
        libqalculate

        # 系统排查与网络排障
        doggo
        xh
        btdu
        trippy
        bandwhich
        smartmontools
        nvme-cli
        compsize
        exfatprogs
        ddcutil
        hyprpicker
        ydotool
        wl-clipboard
        libnotify
        trashy
      ];
    };
}
