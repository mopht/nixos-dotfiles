{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # 文件与文本
    ripgrep
    fd
    fzf
    bat
    jq
    yq
    ouch
    p7zip
    unzip
    unar
    xz
    file
    gh
    fastfetch
    libqalculate

    # 系统排查
    dig
    smartmontools
    nvme-cli
    compsize
    exfatprogs
    ddcutil
    brightnessctl
    hyprpicker
    ydotool
    wl-clipboard
    libnotify
    trash-cli

    # 截图：选区与全屏都交给 satty 标注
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
  ];
}
