_:

{
  flake.modules.nixos.bluetooth = {
    hardware.bluetooth.enable = true;
    hardware.bluetooth.settings.General.Experimental = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.xpadneo.enable = true;
  };
}
