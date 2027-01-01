_:

{
  flake.modules.nixos.host-desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.hardware.intelArc.useXe = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether to probe Intel Arc A750 (56a1) with the xe driver instead of i915.";
      };

      config = {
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

        boot.initrd.kernelModules = [ (if config.hardware.intelArc.useXe then "xe" else "i915") ];

        boot.kernelParams =
          if config.hardware.intelArc.useXe then
            [
              "i915.force_probe=!56a1"
              "xe.force_probe=56a1"
            ]
          else
            [
              "i915.force_probe=56a1"
              "xe.force_probe=!56a1"
            ];

        services.lact.enable = true;

        systemd.services.lactd = {
          environment.LACT_DAEMON_CONFIG_DIR = "/var/lib/lact";
          serviceConfig.StateDirectory = "lact";
        };

        preservation.preserveAt."/persist".directories = [ "/var/lib/lact" ];
      };
    };
}
