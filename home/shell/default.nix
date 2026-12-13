_:

{
  imports = [ ./fastfetch.nix ];

  programs.carapace.enable = true;
  programs.starship.enable = true;

  programs.bat = {
    enable = true;
    config.theme = "ansi";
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
    source = ./starship.toml;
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
    };

    extraConfig = ''
      if ($"($env.HOME)/.local/state/caelestia/sequences.txt" | path exists) {
        open --raw ~/.local/state/caelestia/sequences.txt | print -n
      }
    '';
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
}
