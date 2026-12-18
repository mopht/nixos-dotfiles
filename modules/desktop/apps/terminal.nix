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
      # Caelestia 原生用户模板：scheme 变化时展开到 state 下，Kitty 通过 include 引入
      home.file.".config/caelestia/templates/kitty-colors.conf".source =
        ../../_assets/themes/caelestia-kitty-theme.conf;

      xdg.configFile."kitty/caelestia.conf".source = config.lib.file.mkOutOfStoreSymlink themeStatePath;

      # Caelestia 还没生成主题时兜底建空文件，避免 Kitty 启动报 include 找不到
      home.activation.kitty-caelestia-theme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        theme="${themeStatePath}"
        if [ ! -e "$theme" ]; then
          mkdir -p "$(dirname "$theme")"
          : > "$theme"
        fi
      '';

      # 监听 Caelestia 生成的配色文件变更，向 Kitty 发送 SIGUSR1 热重载配置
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
