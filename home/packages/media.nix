{ pkgs, ... }:

{
  home.packages = with pkgs; [
    anime4k
    ffmpeg
    go-musicfox
    mutagen
    yt-dlp
  ];
}
