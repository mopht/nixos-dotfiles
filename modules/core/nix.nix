{ config, inputs, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.nixos.nix =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.nix-index-database.nixosModules.nix-index
      ];

      nix = {
        channel.enable = false;
        registry.nixpkgs.flake = inputs.nixpkgs;

        # 构建不影响前台交互
        daemonCPUSchedPolicy = "batch";
        daemonIOSchedClass = "idle";

        # Determinate Nix：直接用其 nix 包而不启用 determinate-nixd，
        # 避免 determinate-nixd 启动时改写 /etc/nix/nix.conf 与只读根目录冲突
        package = inputs.determinate.inputs.nix.packages.${pkgs.stdenv.hostPlatform.system}.default;

        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
            "cgroups"
            "auto-allocate-uids"
          ];

          lazy-trees = true;
          eval-cores = 0;
          use-cgroups = true;
          auto-allocate-uids = true;
          use-xdg-base-directories = true;
          fallback = true;

          # 保护 nix-direnv 开发环境依赖不被 GC 误清
          keep-outputs = true;
          keep-derivations = true;

          min-free = 15 * 1024 * 1024 * 1024;
          max-free = 30 * 1024 * 1024 * 1024;
          download-buffer-size = 256 * 1024 * 1024;

          trusted-users = [ username ];

          substituters = [
            "https://nix-community.cachix.org"
            "https://noctalia.cachix.org"
            "https://install.determinate.systems"
            "https://cache.lantian.pub/lantian"
          ];
          trusted-public-keys = [
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
            "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
            "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
          ];
        };

        extraOptions = ''
          !include ${config.sops.templates."nix-access-tokens.conf".path}
        '';
      };

      # 把 cgroup 子树委派给 nix-daemon 管理
      systemd.services.nix-daemon.serviceConfig.Delegate = true;

      nixpkgs = {
        config.allowUnfree = true;
        overlays = [
          inputs.nix-cachyos-kernel.overlays.pinned
          (_final: prev: {
            ouch = prev.ouch.override { enableUnfree = true; };
            apostrophe = prev.apostrophe.override { texliveMedium = prev.emptyDirectory; };
            # television = prev.television.overrideAttrs (old: {
            #   postInstall =
            #     builtins.replaceStrings
            #       [ "target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/assets/tv.1" ]
            #       [ "man/tv.1" ]
            #       old.postInstall;
            # });
          })
        ];
      };

      programs.nh = {
        enable = true;
        flake = "/home/${username}/nixos-config";
        clean = {
          enable = true;
          extraArgs = "--keep-since 14d --keep 10 --keep-one";
        };
      };

      # 自动清理长期未用的 direnv / nix-build GC root，配合 nh clean 回收空间
      services.angrr = {
        enable = true;
        period = "14d";
        timer.enable = true;
      };

      # 来自 nix-index-database：`,` 后接包名即可临时运行
      programs.nix-index-database.comma.enable = true;
    };
}
