{ pkgs, ... }:

{
  programs.fastfetch = {
    enable = true;

    settings = {
      logo = {
        type = "kitty-direct";
        source = "${pkgs.nixos-icons}/share/icons/hicolor/512x512/apps/nix-snowflake.png";
        height = 15;
        padding = {
          top = 3;
          left = 2;
          right = 4;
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
}
