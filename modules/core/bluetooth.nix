_:

{
  flake.modules.nixos.bluetooth = {
    hardware.bluetooth.enable = true;
    hardware.bluetooth.settings.General.Experimental = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.xpadneo.enable = true;

    preservation.preserveAt."/persist".directories = [
      {
        directory = "/var/lib/bluetooth";
        mode = "0700";
      }
    ];
  };
}
