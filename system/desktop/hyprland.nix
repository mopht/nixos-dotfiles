{ inputs, pkgs, ... }:

{
  environment.sessionVariables = {
    QS_ICON_THEME = "Papirus-Dark";
    NIXOS_OZONE_WL = "1";
    # Qt6 优先 Wayland，插件缺失时回退 xcb；Qt5 的 OnlyOffice 在 home/desktop/mime.nix 单独钉回 xcb
    QT_QPA_PLATFORM = "wayland;xcb";
  };

  programs.hyprland.enable = true;
  programs.hyprland.withUWSM = true;
  programs.dconf.enable = true;

  security.polkit.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [
      inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    config.hyprland = {
      default = [
        "hyprland"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [
        "luciole"
        "gtk"
      ];
    };
  };
}
