{ config, pkgs, ... }:

let
  tomlFormat = pkgs.formats.toml { };
in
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

  programs.rmpc = {
    enable = true;
    config = ''
      #![enable(implicit_some)]
      #![enable(unwrap_newtypes)]
      #![enable(unwrap_variant_lambdas)]
      (
        address: "127.0.0.1:6600",
        volume_step: 5,
        scrolloff: 3,
        wrap_navigation: false,
        enable_mouse: true,
        album_art: (
          method: Kitty,
          max_size_px: (width: 800, height: 800),
        ),
      )
    '';
  };

  home.packages = [ pkgs.go-musicfox ];

  xdg.configFile."go-musicfox/config.toml" = {
    force = true;
    source = tomlFormat.generate "go-musicfox-config.toml" {
      startup = {
        enable = true;
        progressOutBounce = true;
        loadingSeconds = 1;
        welcome = "musicfox";
        signIn = false;
        checkUpdate = false;
      };
      main = {
        altScreen = true;
        enableMouseEvent = true;
        frameRate = 10;
        notification = {
          enable = true;
          albumCover = true;
        };
        lyric = {
          show = true;
          showTranslation = true;
          renderMode = "smooth";
          cover = {
            show = true;
            widthRatio = 0.25;
            cornerRadius = 8;
          };
        };
      };
      theme = {
        showTitle = true;
        doubleColumn = true;
        primaryColor = "#ea403f";
        progress.renderMode = "smooth";
      };
      player = {
        engine = "auto";
        songLevel = "higher";
      };
    };
  };
}
