{
  config,
  lib,
  pkgs,
  ...
}:

{
  # Caelestia 原生用户模板：scheme 变化时由 caelestia 展开到 state 下
  home.file.".config/caelestia/templates/yazi-flavor.toml".source = ./caelestia-yazi-theme.toml;

  # flavor.toml 指向 Caelestia 生成的文件，不随 Home Manager 代际固定
  home.file.".config/yazi/flavors/caelestia.yazi/flavor.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.local/state/caelestia/theme/yazi-flavor.toml";

  # Caelestia 还没生成主题时，给 Yazi 一个空 flavor 兜底
  home.activation.yazi-caelestia-theme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    flavor="$HOME/.local/state/caelestia/theme/yazi-flavor.toml"
    if [ ! -e "$flavor" ]; then
      mkdir -p "$(dirname "$flavor")"
      : > "$flavor"
    fi
  '';

  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
    enableNushellIntegration = true;
    enableFishIntegration = true;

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
      joshuto-border = {
        package = pkgs.yaziPlugins.full-border.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            substituteInPlace $out/main.lua --replace-fail \
              'set(ui.Border(ui.Edge.ALL):area(c[2]), opts):style(style),' ""
          '';
        });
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

    # 配色由运行时的 Caelestia flavor 提供；这里只保留结构样式
    theme = {
      flavor = {
        dark = "caelestia";
        light = "caelestia";
      };

      # 去掉 indicator 的 powerline 圆角
      indicator.padding = {
        open = "";
        close = "";
      };

      tabs = {
        sep_inner = {
          open = "";
          close = "";
        };
        sep_outer = {
          open = "";
          close = "";
        };
      };

      status = {
        sep_left = {
          open = "";
          close = "";
        };
        sep_right = {
          open = "";
          close = "";
        };
      };

      # 弹窗也统一用直角
      which.border_set = {
        as = "plain";
      };
      confirm.border_set = {
        as = "plain";
      };
      spot.border_set = {
        as = "plain";
      };
      notify.border_set = {
        as = "plain";
      };
      pick.border_set = {
        as = "plain";
      };
      input.border_set = {
        as = "plain";
      };
      cmp.border_set = {
        as = "plain";
      };
      tasks.border_set = {
        as = "plain";
      };
      help.border_set = {
        as = "plain";
      };
    };
  };
}
