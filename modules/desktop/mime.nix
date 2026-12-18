_:

{
  flake.modules.homeManager.mime =
    { lib, pkgs, ... }:
    let
      mimeFor = desktop: mimes: lib.genAttrs mimes (_: desktop);

      exeMimes = [
        "application/x-windows-exe"
        "application/vnd.microsoft.portable-executable"
        "application/x-ms-dos-executable"
        "application/x-msdownload"
        "application/x-dosexec"
      ];

      # shared-mime-info 把 Windows PE/MZ 归在 application/x-executable 子类下；
      # 注册一个不继承 application/x-executable 的独立 MIME 类型，防止文件管理器按原生可执行文件拦截导致跳过 umu-launcher.desktop。
      windowsExeMime = pkgs.writeTextDir "share/mime/packages/windows-exe.xml" ''
        <?xml version="1.0" encoding="UTF-8"?>
        <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
          <mime-type type="application/x-windows-exe">
            <comment>Windows executable</comment>
            <generic-icon name="application-x-executable"/>
            <magic priority="95">
              <match type="string" value="MZ" offset="0"/>
            </magic>
            <glob pattern="*.exe" weight="80"/>
          </mime-type>
        </mime-info>
      '';

      # 双击运行 .exe 前先切到所在目录，复现系统声明的 Proton-GE 跳过每次联网查更新，
      # 并切断文件管理器的 stdio 管道、记录日志便于排查
      umuOpenExe = pkgs.writeShellApplication {
        name = "umu-open-exe";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.libnotify
          pkgs.umu-launcher
        ];
        text = ''
          exe="$1"
          log_dir="''${XDG_STATE_HOME:-$HOME/.local/state}"
          log_file="$log_dir/umu-open-exe.log"
          mkdir -p "$log_dir"

          export PROTONPATH="''${PROTONPATH:-${pkgs.proton-ge-bin.steamcompattool}}"
          export UMU_RUNTIME_UPDATE="''${UMU_RUNTIME_UPDATE:-0}"

          notify-send -a "umu-launcher" "正在启动" "$(basename -- "$exe")" || true
          cd -- "$(dirname -- "$exe")"
          printf '\n[%s] launching: %s\n' "$(date -Is)" "$exe" >> "$log_file"
          exec umu-run "$exe" </dev/null >>"$log_file" 2>&1
        '';
      };
    in
    {
      home.packages = [ windowsExeMime ];

      xdg.desktopEntries.umu-launcher = {
        name = "umu-launcher";
        comment = "Run Windows executables with umu-launcher";
        exec = "${umuOpenExe}/bin/umu-open-exe %f";
        terminal = false;
        type = "Application";
        noDisplay = true;
        mimeType = exeMimes;
      };

      xdg.mimeApps = {
        enable = true;
        defaultApplications =
          (mimeFor "zen-beta.desktop" [
            "x-scheme-handler/http"
            "x-scheme-handler/https"
            "x-scheme-handler/chrome"
            "text/html"
            "application/x-extension-htm"
            "application/x-extension-html"
            "application/x-extension-shtml"
            "application/xhtml+xml"
            "application/x-extension-xhtml"
            "application/x-extension-xht"
          ])
          // (mimeFor "sioyek.desktop" [
            "application/pdf"
          ])
          // (mimeFor "marktext.desktop" [
            "text/markdown"
            "text/x-markdown"
          ])
          // (mimeFor "onlyoffice-desktopeditors.desktop" [
            "application/msword"
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            "application/vnd.ms-excel"
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            "application/vnd.ms-powerpoint"
            "application/vnd.openxmlformats-officedocument.presentationml.presentation"
            "application/vnd.oasis.opendocument.text"
            "application/vnd.oasis.opendocument.spreadsheet"
            "application/vnd.oasis.opendocument.presentation"
          ])
          // (mimeFor "org.telegram.desktop.desktop" [
            "x-scheme-handler/tg"
            "x-scheme-handler/ton"
            "x-scheme-handler/tonsite"
          ])
          // (mimeFor "dev.noctalia.luciole.desktop" [
            "inode/directory"
          ])
          // (mimeFor "swayimg.desktop" [
            "image/jpeg"
            "image/png"
            "image/webp"
            "image/gif"
            "image/bmp"
            "image/tiff"
            "image/svg+xml"
            "image/avif"
            "image/heif"
            "image/heic"
            "image/jxl"
            "image/x-icon"
            "image/vnd.microsoft.icon"
          ])
          // (mimeFor "mpv.desktop" [
            "audio/mpeg"
            "audio/flac"
            "audio/ogg"
            "audio/mp4"
            "audio/aac"
            "audio/opus"
            "audio/wav"
            "audio/x-wav"
            "audio/webm"
            "audio/x-ape"
            "audio/x-flac"
            "audio/x-vorbis+ogg"
            "audio/x-matroska"
            "video/mp4"
            "video/x-matroska"
            "video/webm"
            "video/quicktime"
            "video/x-msvideo"
            "video/x-flv"
            "video/mpeg"
            "video/ogg"
            "video/mp2t"
            "video/3gpp"
          ])
          // (mimeFor "org.qbittorrent.qBittorrent.desktop" [
            "x-scheme-handler/magnet"
            "application/x-bittorrent"
          ])
          // (mimeFor "umu-launcher.desktop" exeMimes);
      };

      # OnlyOffice 自带 Qt5，不认 `wayland;xcb` 回退写法：复制原 desktop 文件，把所有 Exec 钉到 xcb，
      # 保留 Actions（新建文档等）和完整 MimeType，只改启动方式
      home.file.".local/share/applications/onlyoffice-desktopeditors.desktop".source =
        pkgs.runCommand "onlyoffice-desktopeditors.desktop" { }
          ''
            sed 's|^Exec=|Exec=env QT_QPA_PLATFORM=xcb |' \
              ${pkgs.onlyoffice-desktopeditors}/share/applications/onlyoffice-desktopeditors.desktop > $out
          '';
    };
}
