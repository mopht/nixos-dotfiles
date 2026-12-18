_:

{
  flake.modules.nixos.host-desktop =
    { lib, pkgs, ... }:
    {
      # 保守启动项：systemd-boot 菜单里的 nixos-conservative
      # - 稳定内核（不跟随 CachyOS 内核）
      # - 回到成熟的 i915，而不是实验性的 xe
      # - 关闭 sched_ext/scx 与 LACT GPU 调参
      specialisation.conservative.configuration = {
        boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
        hardware.intelArc.useXe = lib.mkForce false;

        services.scx-loader.enable = lib.mkForce false;
        services.lact.enable = lib.mkForce false;
        systemd.services.lactd.enable = lib.mkForce false;
      };
    };
}
