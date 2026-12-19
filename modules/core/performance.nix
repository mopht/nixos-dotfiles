_:

{
  flake.modules.nixos.performance = {
    # algorithm = "zstd"、memoryPercent = 50 都是上游默认值
    zramSwap.enable = true;

    boot.kernel.sysctl = {
      "vm.page-cluster" = 0;
      "vm.swappiness" = 180;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
    };

    services.power-profiles-daemon.enable = true;
    services.irqbalance.enable = true;
    services.bpftune.enable = true;

    # sched_ext：默认 scx_lavd，可用 scxctl 在线切换
    services.scx-loader = {
      enable = true;
      config.default_sched = "scx_lavd";
    };
  };
}
