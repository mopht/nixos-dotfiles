{ pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./disko.nix
    ./gpu.nix
    ./mounts.nix
    ./storage.nix
    ./specialisations.nix
    ../../system/core.nix
    ../../system/pkgs.nix
    ../../system/sops.nix
    ../../system/network.nix
    ../../system/mihomo.nix
    ../../system/desktop
    ../../system/hardware/audio.nix
    ../../system/hardware/bluetooth.nix
    ../../system/hardware/gaming.nix
  ];

  programs.ydotool.enable = true;
  services.udev.extraRules = ''
    SUBSYSTEM=="misc", KERNEL=="uinput", GROUP="ydotool", MODE="0660", OPTIONS+="static_node=uinput"
  '';

  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  boot.kernel.sysctl = {
    "vm.page-cluster" = 0;
    "vm.swappiness" = 180;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 1;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.systemd-boot.editor = false;
  boot.kernelPackages = pkgs.linuxPackages_zen;

  hardware.i2c.enable = true;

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
