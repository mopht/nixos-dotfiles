{ pkgs, ... }:

{
  programs.sioyek = {
    enable = true;
    config = {
      default_dark_mode = "1";
      should_launch_new_window = "1";
      ui_font = "Noto Sans CJK SC";
      font_size = "14";
    };
  };

  home.packages = with pkgs; [
    # 输入法与通信
    qt6Packages.fcitx5-configtool
    teamspeak6-client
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
    onlyoffice-desktopeditors
    marktext
    swayimg
    upscayl

    # 桌面与系统
    file-roller
    mission-center
    pavucontrol
    bitwarden-desktop
    deepseek-harness

    # Caelestia 运行时
    quickshell
    antigravity-cli
  ];
}
