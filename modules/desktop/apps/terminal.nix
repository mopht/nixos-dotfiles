_:

{
  flake.modules.homeManager.terminal =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      themeStatePath = "${config.home.homeDirectory}/.local/state/caelestia/theme/kitty-colors.conf";
    in
    {
      home.file.".config/caelestia/templates/kitty-colors.conf".source =
        ../../_assets/themes/caelestia-kitty-theme.conf;

      xdg.configFile."kitty/caelestia.conf".source = config.lib.file.mkOutOfStoreSymlink themeStatePath;

      # 首次启动主题还没生成时建个空文件，免得 include 报错
      home.activation.kitty-caelestia-theme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        theme="${themeStatePath}"
        if [ ! -e "$theme" ]; then
          mkdir -p "$(dirname "$theme")"
          : > "$theme"
        fi
      '';

      systemd.user.paths.kitty-theme-reload = {
        Unit.Description = "Watch Caelestia Kitty theme changes";
        Path.PathChanged = themeStatePath;
        Install.WantedBy = [ "graphical-session.target" ];
      };

      systemd.user.services.kitty-theme-reload = {
        Unit.Description = "Reload Kitty colors after Caelestia theme update";
        Service = {
          Type = "oneshot";
          ExecStart = "-${pkgs.procps}/bin/pkill -USR1 -x kitty";
        };
      };

      programs.kitty = {
        enable = true;

        settings = {
          confirm_os_window_close = 0;
          background_opacity = 0.45;
          enable_audio_bell = false;
          scrollback_lines = 10000;
          strip_trailing_spaces = "smart";
          repaint_delay = 6;
          font_family = "Maple Mono NF CN";
          font_size = 17.0;
          shell = "nu";
          window_margin_width = 21.75;
          cursor_shape = "beam";
          cursor_trail = 1;
          cursor_trail_start_threshold = 0;

          "modify_font cell_height" = "+7px";
        };

        extraConfig = ''
          include caelestia.conf
        '';
      };
    };
}
