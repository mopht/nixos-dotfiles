_:

{
  flake.modules.homeManager.music =
    { config, pkgs, ... }:
    let
      tomlFormat = pkgs.formats.toml { };
      musicDir = "${config.home.homeDirectory}/Music/file";
      lyricsCacheDir = "${config.xdg.cacheHome}/rmpc/lyrics";

      # 纯 Shell（ffprobe + jq）on_song_change 钩子：切歌时提取内嵌歌词到 ~/.cache/rmpc/lyrics 并通知 rmpc 索引
      rmpcExtractLyrics = pkgs.writeShellApplication {
        name = "rmpc-extract-lyrics";
        runtimeInputs = with pkgs; [
          coreutils
          ffmpeg
          jq
          rmpc
        ];
        text = ''
          [ "''${HAS_LRC:-}" = "true" ] && exit 0
          rel="''${FILE:-}"
          [ -n "$rel" ] || exit 0

          audio_path="${musicDir}/$rel"
          [ -f "$audio_path" ] || exit 0

          if [ -n "''${LRC_FILE:-}" ]; then
            lrc_path="$LRC_FILE"
          else
            lrc_path="${lyricsCacheDir}/''${rel%.*}.lrc"
          fi

          if [ ! -f "$lrc_path" ]; then
            lyrics="$(
              ffprobe -v quiet -print_format json -show_entries format_tags "$audio_path" \
                | jq -r '
                    (.format.tags // {})
                    | to_entries
                    | map(select((.key | ascii_downcase) | test("^(lyrics|unsyncedlyrics|syncedlyrics|uslt)")))
                    | .[0].value // empty
                  ' \
                | tr -d '\r'
            )"
            [ -n "$lyrics" ] || exit 0

            mkdir -p "$(dirname "$lrc_path")"
            tmp="''${lrc_path}.tmp.$$"
            printf '%s\n' "$lyrics" > "$tmp"
            mv -f "$tmp" "$lrc_path"
          fi

          if [ -n "''${PID:-}" ]; then
            rmpc remote --pid "$PID" indexlrc --path "$lrc_path" || true
          else
            rmpc remote indexlrc --path "$lrc_path" || true
          fi
        '';
      };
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
            on_song_change: ["${rmpcExtractLyrics}/bin/rmpc-extract-lyrics"],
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

      # 仅覆写与默认主题不同的视觉项（其余默认走终端 ANSI 配色与透明背景）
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
