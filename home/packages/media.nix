{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ffmpeg
    mutagen
    yt-dlp
  ];
}
