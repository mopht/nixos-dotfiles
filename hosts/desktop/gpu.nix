{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  # Intel Arc A750 (56a1)：走实验性的 xe，i915 只留给 conservative 启动项
  boot.kernelParams = [
    "i915.force_probe=!56a1"
    "xe.force_probe=56a1"
  ];

  services.lact.enable = true;

  # 只读 /etc 下 lactd 无法创建 /etc/lact/config.yaml，改存到 /var/lib/lact
  systemd.services.lactd = {
    environment.LACT_DAEMON_CONFIG_DIR = "/var/lib/lact";
    serviceConfig.StateDirectory = "lact";
  };
}
