_:

{
  flake.modules.homeManager.shell = {
    programs.carapace.enable = true;
    programs.starship.enable = true;

    programs.bat = {
      enable = true;
      config.theme = "ansi";
    };

    home.sessionVariables = {
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      MANROFFOPT = "-c";
    };

    programs.nix-your-shell = {
      enable = true;
      nix-output-monitor.enable = true;
    };

    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      config.global = {
        warn_timeout = "30s";
        hide_env_diff = true;
      };
    };

    programs.eza = {
      enable = true;
      icons = "always";
      extraOptions = [
        "--group-directories-first"
        "-1"
      ];
    };

    xdg.configFile."starship.toml" = {
      source = ../_assets/shell/starship.toml;
      force = true;
    };

    programs.nushell = {
      loadSessionVariables = true;
      enable = true;
      settings = {
        show_banner = false;
        completions.external.enable = true;
        completions.external.max_results = 100;
        completions.algorithm = "substring";
      };

      shellAliases = {
        ll = "ls -l";
        la = "ls -a";
        nv = "neovide";
        lg = "lazygit";
        lj = "lazyjj";
      };
    };

    programs.atuin = {
      enable = true;
      daemon.enable = true;
      settings = {
        auto_sync = false;
        update_check = false;

        daemon = {
          enabled = true;
          systemd_socket = true;
          autostart = false;
        };

        search_mode = "daemon-fuzzy";

        style = "compact";
        inline_height = 20;
      };
    };

    programs.zoxide = {
      enable = true;
      options = [ "--cmd cd" ];
    };

    programs.television = {
      enable = true;
      enableNushellIntegration = true;
    };

    programs.nix-search-tv = {
      enable = true;
      enableTelevisionIntegration = true;
    };

    programs.fastfetch = {
      enable = true;

      settings = {
        logo = {
          type = "file";
          source = "${../_assets/shell/nixos-ascii.txt}";
          color = {
            "1" = "blue";
            "2" = "cyan";
          };
          padding = {
            top = 2;
            left = 2;
            right = 3;
          };
        };

        display = {
          separator = " ";
          bar = {
            char = {
              elapsed = "■";
              total = "─";
            };
            border = {
              left = "[ ";
              right = " ]";
            };
            width = 10;
          };
        };

        modules = [
          {
            type = "title";
            format = "  Hello! {#36}★ {#34}{user-name}{#37}@{#34}{host-name}";
          }
          {
            type = "custom";
            format = "┌────────────────────────────────────";
          }
          {
            type = "custom";
            format = "{#31}󰍹 OS";
          }
          {
            type = "os";
            key = "├─  Distro";
            keyColor = "red";
            format = "{pretty-name}";
          }
          {
            type = "kernel";
            key = "├─  Kernel";
            keyColor = "red";
            format = "{release}";
          }
          {
            type = "custom";
            format = "{#32}󰇄 Desktop Environment";
          }
          {
            type = "wm";
            key = "├─  WM";
            keyColor = "green";
            format = "{pretty-name}";
          }
          {
            type = "display";
            key = "├─ 󰍹 Display";
            keyColor = "green";
            format = "{width}×{height}@{refresh-rate}Hz [{type}]";
          }
          {
            type = "theme";
            key = "├─  Theme";
            keyColor = "green";
            format = "{theme2}";
          }
          {
            type = "custom";
            format = "{#33}󰆦 Command";
          }
          {
            type = "terminal";
            key = "├─  Term";
            keyColor = "yellow";
            format = "{pretty-name} {version}";
          }
          {
            type = "shell";
            key = "├─ $ Shell";
            keyColor = "yellow";
            format = "{pretty-name} {version}";
          }
          {
            type = "custom";
            format = "{#34}󰒓 Hardware";
          }
          {
            type = "cpu";
            key = "├─  CPU";
            keyColor = "blue";
            format = "{name} @ {freq-max}";
          }
          {
            type = "gpu";
            key = "├─ 󰊴 GPU";
            keyColor = "blue";
            format = "{name}";
          }
          {
            type = "memory";
            key = "├─ 󰍛 Memory";
            keyColor = "blue";
            format = "{percentage-bar} {used} / {total}";
          }
          {
            type = "custom";
            format = "{#35}󰆓 Record";
          }
          {
            type = "uptime";
            key = "├─ 󰔟 Uptime";
            keyColor = "magenta";
          }
          {
            type = "datetime";
            key = "├─ 󰸗 Date";
            keyColor = "magenta";
            format = "{year-short}/{month-pretty}/{day-pretty} {hour-pretty}:{minute-pretty}";
          }
          {
            type = "command";
            key = "├─ 󰔠 OS Age";
            keyColor = "magenta";
            text = "birth=$(stat -c %W /persist); now=$(date +%s); echo $(( (now - birth) / 86400 )) days";
          }
          {
            type = "custom";
            format = "└─── {#35}○ {#34}󰁞 {#33}󰐊 {#32}󰄬 {#31}󰅖 {#36}󰀄 {#37}● {#}───";
          }
        ];
      };
    };
  };
}
