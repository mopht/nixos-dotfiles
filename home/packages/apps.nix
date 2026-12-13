{ pkgs, ... }:

{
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

    # 文档与图像
    onlyoffice-desktopeditors
    typora
    sioyek
    swayimg
    upscayl

    # 桌面与系统
    nautilus
    file-roller
    ffmpegthumbnailer
    mission-center
    pavucontrol
    bitwarden-desktop
    deepseek-harness

    # Caelestia 运行时
    quickshell
    antigravity-cli
  ];
}
