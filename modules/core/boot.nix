{ inputs, ... }:

{
  flake.modules.nixos.boot =
    { lib, pkgs, ... }:
    {
      imports = [
        inputs.lanzaboote.nixosModules.lanzaboote
      ];

      boot.loader = {
        # 由 Lanzaboote 接管 systemd-boot 以支持 Secure Boot
        systemd-boot.enable = lib.mkForce false;

        efi.canTouchEfiVariables = true;
        timeout = 1;
      };

      boot.lanzaboote = {
        enable = true;
        # 放在 /var/lib/sbctl（sbctl 默认路径），避开只读 /etc
        pkiBundle = "/var/lib/sbctl";
        autoGenerateKeys.enable = true;
        configurationLimit = 4;
        bootCounting.initialTries = 3;
        settings.editor = false;

        # 配合 LUKS TPM2 自动解锁，
        # 锁定固件（0）、引导器/UKI（4）与 Secure Boot 策略（7）
        measuredBoot = {
          enable = true;
          pcrs = [
            0
            4
            7
          ];
        };
      };

      security.tpm2.enable = true;

      preservation.preserveAt."/persist".directories = [
        "/var/lib/sbctl"
        "/var/lib/pcrlock.d"
      ];

      # 首次生成密钥时防止 fwupd-efi 抢在 generate-sb-keys 之前导致读不到 db.key
      systemd.services.fwupd-efi.after = [ "generate-sb-keys.service" ];

      environment.systemPackages = [ pkgs.sbctl ];

      boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-lto-x86_64-v3;

      # tmpfs 根目录下 machine-id 默认每次启动随机生成，这里固定成固件里的值
      boot.kernelParams = [
        "quiet"
        "udev.log_level=3"
        "rd.udev.log_level=3"
        "systemd.machine_id=firmware"
        "video=1920x1080@165"
      ];

      boot.kernel.sysctl = {
        "kernel.sysrq" = 1;
        "kernel.kptr_restrict" = 2;
        "kernel.dmesg_restrict" = 1;
        "kernel.unprivileged_bpf_disabled" = 1;
        "net.core.bpf_jit_harden" = 2;
        "fs.protected_fifos" = 2;
        "fs.protected_regular" = 2;
      };

      console = {
        font = "Lat2-Terminus16";
        useXkbConfig = true;
      };
    };
}
