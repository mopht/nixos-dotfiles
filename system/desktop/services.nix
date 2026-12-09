_:

{
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.fwupd.enable = true;
  services.smartd.enable = true;
  services.upower.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = false;
    openFirewall = true;
  };
}
