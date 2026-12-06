{ pkgs, username, ... }:

{
  environment.sessionVariables = {
    QS_ICON_THEME = "Papirus-Dark";
    NIXOS_OZONE_WL = "1";
    # Qt6 优先 Wayland，插件缺失时回退 xcb；Qt5 的 OnlyOffice 在 home/misc.nix 单独钉回 xcb
    QT_QPA_PLATFORM = "wayland;xcb";
  };
  programs.hyprland.enable = true;
  programs.hyprland.withUWSM = true;
  programs.dconf.enable = true;
  services.dbus.implementation = "broker";
  security.polkit.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.fwupd.enable = true;
  services.smartd.enable = true;

  boot.loader.systemd-boot.memtest86.enable = true;
  hardware.enableRedistributableFirmware = true;

  systemd.oomd.enable = true;

  xdg.portal = {
    enable = true;
    config.hyprland = {
      default = [
        "hyprland"
        "gtk"
      ];
      "org.freedesktop.impl.portal.Settings" = [ "gtk" ];
    };
  };

  services.upower.enable = true;
  services.gnome.gnome-keyring.enable = true;
  services.sunshine = {
    enable = true;
    autoStart = false;
    openFirewall = true;
  };

  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "uwsm start hyprland-uwsm.desktop";
        user = username;
      };
      default_session = {
        command = "${pkgs.greetd}/bin/agreety --cmd 'uwsm start hyprland-uwsm.desktop'";
        user = "greeter";
      };
    };
  };

  imports = [ ./fcitx5.nix ];
}
