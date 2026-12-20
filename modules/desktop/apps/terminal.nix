_:

{
  flake.modules.homeManager.terminal =
    { pkgs, ... }:
    {
      programs.caelestia.userTemplates."kitty-colors.conf" = {
        template = ../../_assets/themes/caelestia-kitty-theme.conf;
        target = "kitty/caelestia.conf";
        ensureEmpty = true;
        reloadExec = "-${pkgs.procps}/bin/pkill -USR1 -x kitty";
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
