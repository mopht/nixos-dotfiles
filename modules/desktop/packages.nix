_:

{
  flake.modules.homeManager.packages =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      ocrTesseract = pkgs.tesseract.override {
        enableLanguages = [
          "eng"
          "chi_sim"
          "jpn"
        ];
      };

      profile = "${pkgs.dsh-tui}/share/dsh-tui-profile";
      profileDir = "${config.home.homeDirectory}/.dsh/profiles/dsh-tui";
      marker = "${config.home.homeDirectory}/.dsh/profiles/.dsh-tui.nix-store";
    in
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

      programs.satty = {
        enable = true;
        settings = {
          general = {
            early-exit = true;
            initial-tool = "brush";
            copy-command = "wl-copy";
            output-filename = "${config.home.homeDirectory}/Pictures/Screenshots/satty-%Y%m%d-%H%M%S.png";
            save-after-copy = false;
            # early-exit 退出会立刻删掉 /tmp 下的临时缩略图，导致通知图标变紫黑缺失格
            notification-thumbnail = "app-icon";
          };
          font.family = "Maple Mono NF CN";
        };
      };

      # dsh 每次启动都会重写 profile 的 cordis.yml，而且模块解析要求 profile 目录是
      # 真实路径，所以在代际切换时用 reflink 复制一份可写 profile，版本变了才重新复制。
      home.activation.dsh-tui-profile = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        profile_dir="${profileDir}"
        marker="${marker}"
        want="${profile}"

        if [ ! -f "$marker" ] || [ "$(cat "$marker")" != "$want" ]; then
          rm -rf "$profile_dir"
          mkdir -p "$profile_dir"
          cp -a --reflink=auto "$want"/. "$profile_dir"/
          chmod -R u+w "$profile_dir"
          printf '%s\n' "$want" > "$marker"
        fi
      '';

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
        (apostrophe.override { texliveMedium = emptyDirectory; })
        swayimg
        upscayl

        # 桌面与系统
        mission-center
        pwvucontrol
        bitwarden-desktop
        deepseek-harness
        antigravity-cli
        dsh-tui

        # 开发
        neovim
        neovide
        tree-sitter
        tree-sitter-grammars.tree-sitter-koka
        lua-language-server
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

        # 截图、OCR 与硬件录屏
        grim
        slurp
        ocrTesseract
        wl-screenrec
        (writeShellScriptBin "screenshot-region" ''
          set -euo pipefail
          region="$(${slurp}/bin/slurp)" || exit 0
          ${grim}/bin/grim -g "$region" - | ${satty}/bin/satty --filename -
        '')
        (writeShellScriptBin "screenshot-full" ''
          ${grim}/bin/grim - | ${satty}/bin/satty --filename -
        '')
        (writeShellScriptBin "screenshot-ocr" ''
          set -euo pipefail
          region="$(${slurp}/bin/slurp)" || exit 0
          text="$(${grim}/bin/grim -g "$region" - | ${ocrTesseract}/bin/tesseract - - -l chi_sim+eng+jpn 2>/dev/null | ${gnused}/bin/sed -e '/^[[:space:]]*$/d')"
          if [ -n "$text" ]; then
            printf '%s' "$text" | ${wl-clipboard}/bin/wl-copy
            ${libnotify}/bin/notify-send -a "OCR" "已复制到剪贴板" "$text"
          else
            ${libnotify}/bin/notify-send -a "OCR" "未识别到文字"
          fi
        '')
        (writeShellScriptBin "screenrec-toggle" ''
          set -euo pipefail
          if ${procps}/bin/pkill -INT -x wl-screenrec 2>/dev/null; then
            ${libnotify}/bin/notify-send -a "wl-screenrec" "录屏已停止" "文件保存在 ~/Videos/Recordings"
            exit 0
          fi

          out_dir="$HOME/Videos/Recordings"
          ${coreutils}/bin/mkdir -p "$out_dir"
          out_file="$out_dir/$(${coreutils}/bin/date +%Y-%m-%d_%H-%M-%S).mp4"

          args=(--codec hevc -f "$out_file")
          if [ "''${1:-}" = "region" ]; then
            region="$(${slurp}/bin/slurp)" || exit 0
            args=(-g "$region" "''${args[@]}")
          fi

          ${libnotify}/bin/notify-send -a "wl-screenrec" "开始录屏" "$(${coreutils}/bin/basename "$out_file")"
          exec ${wl-screenrec}/bin/wl-screenrec "''${args[@]}"
        '')
      ];
    };
}
