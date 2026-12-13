{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ffmpeg
    go-musicfox
    mutagen
    yt-dlp
  ];
}
