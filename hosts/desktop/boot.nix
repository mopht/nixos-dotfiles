{ pkgs, ... }:

{
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 10;
    systemd-boot.editor = false;
    systemd-boot.memtest86.enable = true;

    # 新代际连扣 3 次自动回退，起不来也不必手动进菜单
    systemd-boot.bootCounting = {
      enable = true;
      tries = 3;
    };

    efi.canTouchEfiVariables = true;
    timeout = 1;
  };

  boot.kernelPackages = pkgs.linuxPackages_zen;

  # 只读 /etc 下 machine-id 默认每次启动随机生成，这里固定成固件里的值
  boot.kernelParams = [
    "quiet"
    "systemd.machine_id=firmware"
  ];

  console = {
    font = "Lat2-Terminus16";
    useXkbConfig = true;
  };
}
