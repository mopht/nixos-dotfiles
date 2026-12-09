{ config, ... }:

{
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

  # MPRIS 控制 + TUI 客户端
  services.mpdris2-rs.enable = true;
  programs.rmpc.enable = true;
}
