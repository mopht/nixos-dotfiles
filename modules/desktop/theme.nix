_:

{
  flake.modules.homeManager.theme =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.theme.fontPackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = with pkgs; [
          eb-garamond
          noto-fonts
          noto-fonts-color-emoji
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
          maple-mono.NF-CN
        ];
      };

      config = {
        dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

        qt = {
          enable = true;
          platformTheme = {
            name = "qtengine";
            package = pkgs.qtengine;
          };
          style.package = pkgs.darkly;
        };

        gtk = {
          enable = true;
          theme = {
            name = "adw-gtk3-dark";
            package = pkgs.adw-gtk3;
          };
          iconTheme = {
            name = "Papirus-Dark";
            package = pkgs.papirus-icon-theme;
          };
          gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
          gtk3.extraConfig = {
            gtk-application-prefer-dark-theme = true;
          };
        };

        fonts.fontconfig = {
          enable = true;
          antialiasing = true;
          hinting = "slight";
          subpixelRendering = "rgb";
          defaultFonts = {
            sansSerif = [
              "Noto Sans"
              "Noto Sans CJK SC"
            ];
            serif = [
              "EB Garamond"
              "Noto Serif CJK SC"
            ];
            monospace = [
              "Maple Mono NF CN"
              "Cascadia Code"
            ];
            emoji = [ "Noto Color Emoji" ];
          };
        };

        home.packages = [
          pkgs.adwaita-icon-theme
          pkgs.cascadia-code
        ]
        ++ config.theme.fontPackages;

        home.pointerCursor = {
          enable = true;
          name = "Bibata-Modern-Classic";
          size = 24;
          package = pkgs.bibata-cursors;
          gtk.enable = true;
        };
      };
    };
}
