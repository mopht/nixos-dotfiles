{ pkgs, inputs, ... }:

{
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    qt6Packages.fcitx5-configtool
    qtengine
    darkly
    teamspeak6-client
    qbittorrent
    anime4k
    prismlauncher
    telegram-desktop
    go-musicfox
    onlyoffice-desktopeditors
    fastfetch
    yt-dlp
    gobject-introspection
    deepseek-harness

    quickshell

    antigravity-cli
    typora
    swayimg
    upscayl
    nautilus
    ffmpegthumbnailer
    file-roller
    sioyek
    mission-center

    umu-launcher
    localsend
    mangohud
    goverlay

    neovim
    neovide
    tree-sitter

    tree-sitter-grammars.tree-sitter-koka
    nixd
    lua-language-server

    cascadia-code
    source-han-sans
    source-han-serif
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif

    maple-mono.NF-CN
    maple-mono.NF

    lazyjj
    jujutsu
    trash-cli
    pavucontrol
    hyprpicker
    ydotool
    wl-clipboard
    ripgrep
    jq
    ouch
    p7zip
    fzf
    libnotify
    xz
    fd
    file
    unzip
    unar
    gh
    bat

    exfatprogs
    ddcutil
    brightnessctl
    libqalculate
    grim
    slurp
    satty
    (writeShellScriptBin "screenshot-region" ''
      set -euo pipefail
      region="$(${slurp}/bin/slurp)" || exit 0
      ${grim}/bin/grim -g "$region" - | ${satty}/bin/satty --filename -
    '')
    (writeShellScriptBin "screenshot-full" ''
      ${grim}/bin/grim - | ${satty}/bin/satty --filename -
    '')
    libcava

    ffmpeg
    mutagen

    (python3.withPackages (
      ps: with ps; [
        python-pptx
        pyzmq
        rawpy
        pillow-heif
        pillow
        vips
      ]
    ))
  ];

  services.flatpak.uninstallUnmanaged = true;
  services.flatpak.packages = [
    "com.github.tchx84.Flatseal"
    "com.qq.QQ"
    "com.tencent.WeChat"
    "com.spotify.Client"
  ];

  services.flatpak.overrides.settings = {
    global = {
      Environment = {
        GTK_THEME = "Adwaita:dark";
        XCURSOR_THEME = "Bibata-Modern-Classic";
        XCURSOR_SIZE = "24";
      };
    };
  };
}
