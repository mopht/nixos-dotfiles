{
  config,
  lib,
  pkgs,
  ...
}:

let
  mimeFor = desktop: mimes: lib.genAttrs mimes (_: desktop);
in
{
  services.kdeconnect = {
    enable = true;
    indicator = true;
  };
  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music/file";
    playlistDirectory = "${config.home.homeDirectory}/Music/playlists";
    dataDir = "${config.xdg.stateHome}/mpd";
    extraConfig = ''
      audio_output {
        type "pipewire"
        name "PipeWire"
      }
    '';
  };

  programs.btop.enable = true;

  services.hyprpolkitagent.enable = true;

  services.cliphist = {
    enable = true;
    allowImages = true;
  };

  services.wl-clip-persist = {
    enable = true;
    clipboardType = "regular";
  };

  services.easyeffects.enable = true;

  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "auto";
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
      // (mimeFor "typora.desktop" [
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
      // (mimeFor "org.gnome.Nautilus.desktop" [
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
      // (mimeFor "org.gnome.FileRoller.desktop" [
        "application/zip"
        "application/x-tar"
        "application/x-7z-compressed"
        "application/x-rar"
        "application/vnd.rar"
        "application/gzip"
        "application/x-gzip"
        "application/x-bzip2"
        "application/x-xz"
        "application/zstd"
        "application/x-compressed-tar"
        "application/x-bzip-compressed-tar"
        "application/x-xz-compressed-tar"
        "application/x-zstd-compressed-tar"
      ])
      // (mimeFor "org.qbittorrent.qBittorrent.desktop" [
        "x-scheme-handler/magnet"
        "application/x-bittorrent"
      ]);
  };

  # OnlyOffice 自带 Qt5，不认 `wayland;xcb` 回退写法：复制原 desktop 文件，把所有 Exec 钉到 xcb，
  # 保留 Actions（新建文档等）和完整 MimeType，只改启动方式
  home.file.".local/share/applications/onlyoffice-desktopeditors.desktop".source =
    pkgs.runCommand "onlyoffice-desktopeditors.desktop" { }
      ''
        sed 's|^Exec=|Exec=env QT_QPA_PLATFORM=xcb |' \
          ${pkgs.onlyoffice-desktopeditors}/share/applications/onlyoffice-desktopeditors.desktop > $out
      '';

  home.file.".config/clangd/config.yaml".text = ''
    # Global settings for all files
    CompileFlags:
      Add: [-Wall, -Wextra]

    ---
    # Settings strictly for C++ files
    If:
      PathMatch: [.*\.cpp, .*\.hpp, .*\.cc]
    CompileFlags:
      Add: [-std=c++26, -stdlib=libc++, -xc++]

    ---
    # Settings strictly for C files
    If:
      PathMatch: .*\.c
    CompileFlags:
      Add: [-std=c17, -xc]
  '';
}
