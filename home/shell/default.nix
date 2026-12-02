{ username, ... }:

{
  programs.fish.enable = true;
  programs.carapace.enable = true;
  programs.starship.enable = true;

  programs.nix-your-shell = {
    enable = true;
    nix-output-monitor.enable = true;
  };

  xdg.configFile."starship.toml" = {
    source = ./starship.toml;
    force = true;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.eza = {
    enable = true;
    icons = "always";
    extraOptions = [
      "--group-directories-first"
      "-1"
    ];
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
    };

    extraConfig = ''
      if ($"($env.HOME)/.local/state/caelestia/sequences.txt" | path exists) {
        open --raw ~/.local/state/caelestia/sequences.txt | print -n
      }
    '';
  };

  programs.zoxide = {
    enable = true;
    options = [ "--cmd cd" ];
  };

  programs.kitty = {
    enable = true;

    settings = {
      confirm_os_window_close = 0;
      background_opacity = 0.45;
      enable_audio_bell = false;
      font_family = "Maple Mono NF CN";
      font_size = 17.0;
      shell = "nu";
      window_margin_width = 21.75;
      cursor_shape = "beam";
      cursor_trail = 1;
      cursor_trail_start_threshold = 0;

      "modify_font cell_height" = "+7px";
    };
  };

  programs.ghostty = {
    enable = true;

    settings = {
      theme = "Catppuccin Frappe";
      font-family = "Maple Mono NF CN";
      font-size = 17;
      background-opacity = 0.45;
      background-blur = true;
      window-padding-x = 22;
      window-padding-y = 22;
      cursor-style = "bar";
      adjust-cell-height = 7;
      window-decoration = false;
      confirm-close-surface = false;
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = username;
      include.path = "/run/secrets/git-email";
    };
  };
}
