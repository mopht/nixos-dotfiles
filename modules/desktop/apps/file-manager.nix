{ inputs, ... }:

{
  flake.modules.homeManager.file-manager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      themeDir = "${config.home.homeDirectory}/.local/state/caelestia/theme";

      noSep = {
        open = "";
        close = "";
      };

      plainBorders =
        lib.genAttrs
          [
            "which"
            "confirm"
            "spot"
            "notify"
            "pick"
            "input"
            "cmp"
            "tasks"
            "help"
          ]
          (_: {
            border_set.as = "plain";
          });
    in
    {
      imports = [
        inputs.luciole.homeModules.default
      ];

      home.file = {
        ".config/caelestia/templates/yazi-flavor.toml".source =
          ../../_assets/themes/caelestia-yazi-theme.toml;
        ".config/caelestia/templates/luciole-colors.toml".source =
          ../../_assets/themes/caelestia-luciole-theme.toml;
      };

      xdg.configFile = {
        "yazi/flavors/caelestia.yazi/flavor.toml".source =
          config.lib.file.mkOutOfStoreSymlink "${themeDir}/yazi-flavor.toml";
        "luciole/colors.toml".source =
          config.lib.file.mkOutOfStoreSymlink "${themeDir}/luciole-colors.toml";
      };

      home.activation.yazi-caelestia-theme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        flavor="${themeDir}/yazi-flavor.toml"
        if [ ! -e "$flavor" ]; then
          mkdir -p "$(dirname "$flavor")"
          : > "$flavor"
        fi
      '';

      programs.luciole = {
        enable = true;
        # 生成 ~/.config/luciole/config.toml 作为基础配置；
        # 图形界面 Ctrl+, 修改会写入 ~/.config/luciole/settings.toml 并优先覆盖同名项
        settings = {
          schema_version = 1;

          browser = {
            view_mode = "grid";
            remember_folder_views = true;
            grid_icon_size = 80;
            density = "compact";
            show_hidden = true;
            directories_first = true;
            sort_by = "name";
            sort_descending = false;

            show_sidebar = true;
            sidebar_width = 180;
            show_preview = true;
            preview_width = 320;
            always_show_status_bar = true;

            color_scheme = "auto";
            background_opacity = 1;
            corner_radius_scale = 1.0;
            use_ssd = true;

            activation_mode = "double_click";
            typing_mode = "filter";
            browse_archives = true;
            terminal_command = "kitty";
            date_format = "friendly";
            time_format = "24h";

            thumbnail_policy = "local";
            thumbnail_max_file_mib = 128;
            thumbnail_cache_mib = 1024;
          };
        };
      };

      programs.yazi = {
        enable = true;
        shellWrapperName = "y";
        enableNushellIntegration = true;

        # poppler-utils / resvg / ffmpeg / 7zz / imagemagick 已由 nixpkgs 的 yazi 包装器自带
        extraPackages = with pkgs; [
          mediainfo
          ouch
        ];

        settings = {
          mgr = {
            show_hidden = true;
            show_symlink = true;
            sort_by = "natural";
            sort_dir_first = true;
            linemode = "size";
            ratio = [
              1
              4
              4
            ];
            scrolloff = 5;
          };

          preview = {
            tab_size = 2;
            image_filter = "catmull-rom";
            image_quality = 90;
          };

          opener.extract = [
            {
              run = ''ouch d -y "$@"'';
              desc = "Extract here with ouch";
              for = "unix";
            }
          ];

          plugin = {
            prepend_preloaders = [
              {
                mime = "{audio,video,image}/*";
                run = "mediainfo";
              }
              {
                mime = "application/subrip";
                run = "mediainfo";
              }
            ];

            prepend_previewers = [
              {
                mime = "application/{*zip,tar,bzip2,7z*,rar,xz,zstd,java-archive}";
                run = "ouch --show-file-icons";
              }
              {
                mime = "{audio,video,image}/*";
                run = "mediainfo";
              }
              {
                mime = "application/subrip";
                run = "mediainfo";
              }
            ];
          };
        };

        plugins = {
          full-border = {
            package = pkgs.yaziPlugins.full-border;
            setup = true;
            settings.set = "plain";
          };

          ouch = pkgs.yaziPlugins.ouch;
          mediainfo = pkgs.yaziPlugins.mediainfo;
        };

        # 默认 arrow next/prev 会绕回；改用 offset 步进，到首尾停住
        keymap = {
          mgr.prepend_keymap = [
            {
              on = "j";
              run = "arrow 1";
              desc = "Next file";
            }
            {
              on = "k";
              run = "arrow -1";
              desc = "Previous file";
            }
            {
              on = "<Down>";
              run = "arrow 1";
              desc = "Next file";
            }
            {
              on = "<Up>";
              run = "arrow -1";
              desc = "Previous file";
            }
            {
              on = "C";
              run = "plugin ouch";
              desc = "Compress with ouch";
            }
          ];
        };

        theme = {
          flavor = {
            dark = "caelestia";
            light = "caelestia";
          };

          indicator.padding = noSep;
          tabs = {
            sep_inner = noSep;
            sep_outer = noSep;
          };
          status = {
            sep_left = noSep;
            sep_right = noSep;
          };
        }
        // plainBorders;
      };
    };
}
