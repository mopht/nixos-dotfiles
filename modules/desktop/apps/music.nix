_:

{
  flake.modules.homeManager.music =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      tomlFormat = pkgs.formats.toml { };
      musicDir = "${config.home.homeDirectory}/Music/file";
      lyricsCacheDir = "${config.xdg.cacheHome}/rmpc/lyrics";

      rmpcExtractLyrics = pkgs.writers.writeNuBin "rmpc-extract-lyrics" ''
        if ($env.HAS_LRC? | default "") == "true" { exit 0 }
        let rel = ($env.FILE? | default "")
        if ($rel | is-empty) { exit 0 }

        let audio_path = ("${musicDir}" | path join $rel)
        if ($audio_path | path type) != "file" { exit 0 }

        let lrc_env = ($env.LRC_FILE? | default "")
        let lrc_path = if ($lrc_env | is-not-empty) {
          $lrc_env
        } else {
          "${lyricsCacheDir}" | path join ($rel | path parse | update extension "lrc" | path join)
        }

        if ($lrc_path | path type) != "file" {
          let probe = (^${pkgs.ffmpeg}/bin/ffprobe -v quiet -print_format json -show_entries format_tags $audio_path | complete)
          if $probe.exit_code != 0 { exit 0 }

          let lyrics = (
            $probe.stdout
            | from json
            | get -o format.tags
            | default {}
            | transpose key value
            | where { ($in.key | str downcase) =~ '^(lyrics|unsyncedlyrics|syncedlyrics|uslt)' }
            | get -o 0.value
            | default ""
            | str replace --all "\r" ""
          )
          if ($lyrics | is-empty) { exit 0 }

          mkdir ($lrc_path | path dirname)
          let tmp = $"($lrc_path).tmp.($nu.pid)"
          $"($lyrics)\n" | save --force $tmp
          mv --force $tmp $lrc_path
        }

        let pid = ($env.PID? | default "")
        if ($pid | is-not-empty) {
          ^${pkgs.rmpc}/bin/rmpc remote --pid $pid indexlrc --path $lrc_path | complete | ignore
        } else {
          ^${pkgs.rmpc}/bin/rmpc remote indexlrc --path $lrc_path | complete | ignore
        }
      '';
    in
    {
      services.mpd = {
        enable = true;
        musicDirectory = musicDir;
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
          #![enable(unwrap_variant_newtypes)]
          (
            address: "127.0.0.1:6600",
            theme: "default",
            cache_dir: "~/.cache/rmpc",
            lyrics_dir: "${lyricsCacheDir}",
            on_song_change: ["${lib.getExe rmpcExtractLyrics}"],
            scrolloff: 5,
            rewind_to_start_sec: 5,
            select_current_song_on_change: true,
            ignore_leading_the: true,
            enable_lyrics_hot_reload: true,
            album_art: (
              method: Kitty,
              max_size_px: (width: 1000, height: 1000),
            ),
          )
        '';
      };

      xdg.configFile."rmpc/themes/default.ron".text = ''
        #![enable(implicit_some)]
        #![enable(unwrap_newtypes)]
        #![enable(unwrap_variant_newtypes)]
        (
          format_tag_separator: " · ",
          borders_style: (fg: "dark_gray"),
          highlight_border_style: (fg: "blue"),
          symbols: (
            song: "󰎈 ",
            dir: "󰉋 ",
            playlist: "󰲸 ",
            marker: "󰄬 ",
            ellipsis: "…",
          ),
          progress_bar: (
            symbols: ["─", "━", "●", "─", "─"],
            track_style: (fg: "dark_gray"),
            elapsed_style: (fg: "blue"),
            thumb_style: (fg: "cyan"),
            use_track_when_empty: true,
          ),
          scrollbar: (
            symbols: ["│", "┃", "", ""],
            track_style: (fg: "dark_gray"),
            ends_style: (),
            thumb_style: (fg: "blue"),
          ),
        )
      '';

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
    };
}
