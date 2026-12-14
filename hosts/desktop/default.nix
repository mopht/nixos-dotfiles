_:

{
  imports = [
    ./boot.nix
    ./disko.nix
    ./gpu.nix
    ./hardware.nix
    ./mounts.nix
    ./performance.nix
    ./preservation.nix
    ./specialisations.nix
    ./storage.nix

    ../../system/core.nix
    ../../system/desktop
    ../../system/hardware/audio.nix
    ../../system/hardware/bluetooth.nix
    ../../system/hardware/gaming.nix
    ../../system/mihomo.nix
    ../../system/network.nix
    ../../system/nix.nix
    ../../system/pkgs.nix
    ../../system/sops.nix
  ];

  hardware.i2c.enable = true;

  # ydotool 走 uinput；用户已在 system/core.nix 里加入 ydotool 组
  programs.ydotool.enable = true;
  services.udev.extraRules = ''
    SUBSYSTEM=="misc", KERNEL=="uinput", GROUP="ydotool", MODE="0660", OPTIONS+="static_node=uinput"
  '';
}
