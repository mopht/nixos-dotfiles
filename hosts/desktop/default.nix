{ pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./gpu.nix
    ./mounts.nix
    ./storage.nix
    ../../system/core.nix
    ../../system/pkgs.nix
    ../../system/sops.nix
    ../../system/network.nix
    ../../system/desktop
    ../../system/hardware/audio.nix
    ../../system/hardware/bluetooth.nix
    ../../system/hardware/gaming.nix
  ];

  zramSwap = {
    enable = true;
    memoryPercent = 25;
    algorithm = "zstd";
  };

  boot.kernel.sysctl = {
    "vm.page-cluster" = 0;
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.editor = false;
  boot.kernelPackages = pkgs.linuxPackages_zen;

  system.etc.overlay.enable = true;
  system.etc.overlay.mutable = false;
  services.userborn.enable = true;

  hardware.i2c.enable = true;

  boot.kernel.sysctl."vm.swappiness" = 180;

  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.fwupd.enable = true;
  services.smartd.enable = true;

  boot.loader.systemd-boot.bootCounting = {
    enable = true;
    tries = 3;
  };

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };

  services.lact.enable = true;

  # 只读 /etc 下 lactd 无法创建 /etc/lact/config.yaml，改存到 /var/lib/lact
  systemd.services.lactd = {
    environment.LACT_DAEMON_CONFIG_DIR = "/var/lib/lact";
    serviceConfig.StateDirectory = "lact";
  };

  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };
}
