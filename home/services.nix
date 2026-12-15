_:

{
  services.kdeconnect = {
    enable = true;
    indicator = true;
  };

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "caelestia";
      theme_background = false;
    };
  };

  services.hyprpolkitagent.enable = true;

  services.cliphist = {
    enable = true;
    allowImages = true;
  };

  services.wl-clip-persist = {
    enable = true;
    clipboardType = "regular";
  };

  services.easyeffects.enable = true;

  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "auto";
  };
}
