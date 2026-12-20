_:

{
  flake.modules.nixos.host-desktop =
    { lib, pkgs, ... }:
    {
      specialisation.conservative.configuration = {
        boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
        hardware.intelArc.useXe = lib.mkForce false;

        services.scx-loader.enable = lib.mkForce false;
        services.lact.enable = lib.mkForce false;
        systemd.services.lactd.enable = lib.mkForce false;
      };
    };
}
