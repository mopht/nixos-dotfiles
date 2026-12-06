{
  lib,
  pkgs,
  inputs,
  ...
}:

let
  # 上游 nixpkgs 的 dartFixupHook 与 localsend 包装脚本把 LD_LIBRARY_PATH 拼坏了
  # （包含字面双引号和未展开的 $out），用 symlinkJoin 外包一层补齐运行库路径，
  # 避免触发 Flutter/Rust 源码重编；上游修复后可改回直接用 localsend。
  localsendWrapped = pkgs.symlinkJoin {
    name = "localsend-wrapped-${pkgs.localsend.version}";
    paths = [ pkgs.localsend ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm "$out/bin/localsend_app"
      makeWrapper "${pkgs.localsend}/bin/localsend_app" "$out/bin/localsend_app" \
        --inherit-argv0 \
        --prefix LD_LIBRARY_PATH : "${
          lib.makeLibraryPath [ pkgs.zlib ]
        }:${pkgs.localsend}/app/localsend/lib"
    '';
    inherit (pkgs.localsend) meta;
  };
in
{
  imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    qt6Packages.fcitx5-configtool
    teamspeak6-client
    qbittorrent
    anime4k
    prismlauncher
    telegram-desktop
    go-musicfox
    onlyoffice-desktopeditors
    fastfetch
    yt-dlp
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
    localsendWrapped
    mangohud
    goverlay

    neovim
    neovide
    tree-sitter

    tree-sitter-grammars.tree-sitter-koka
    nixd
    lua-language-server

    cascadia-code
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif

    maple-mono.NF-CN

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

  # 已全部迁入 NixPak（home/apps/nixpak.nix），清空声明以配合 uninstallUnmanaged 自动清理旧 Flatpak；
  # 确认无需 Flatpak 兜底后，可再彻底移除 nix-flatpak 与 services.flatpak.enable。
  services.flatpak.uninstallUnmanaged = true;
  services.flatpak.packages = [ ];

  services.flatpak.overrides.settings = {
    global = {
      Environment = {
        GTK_THEME = "Adwaita:dark";
        XCURSOR_THEME = "Bibata-Modern-Classic";
        XCURSOR_SIZE = "24";
        XMODIFIERS = "@im=fcitx";
        QT_IM_MODULE = "fcitx";
        GTK_IM_MODULE = "fcitx";
      };
    };
  };
}
