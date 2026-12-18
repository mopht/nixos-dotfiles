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
        registry.nixpkgs.flake = inputs.nixpkgs;

        # 构建不影响前台交互：daemon 用 batch CPU 与 idle IO 调度
        daemonCPUSchedPolicy = "batch";
        daemonIOSchedClass = "idle";

        # Determinate Nix：直接用其 nix 包而不启用 determinate-nixd，
        # 避免 determinate-nixd 启动时改写 /etc/nix/nix.conf 与只读 /etc overlay 冲突
        package = inputs.determinate.inputs.nix.packages.${pkgs.stdenv.hostPlatform.system}.default;

        optimise = {
          automatic = true;
          dates = [ "Sun *-*-* 20:00:00" ];
        };

        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
            "cgroups"
          ];

          # 按需读取 Flake 源码（不整仓拷进 /nix/store）+ 自动并行求值 + cgroup 隔离构建进程
          lazy-trees = true;
          eval-cores = 0;
          use-cgroups = true;
          use-xdg-base-directories = true;
          fallback = true;

          # 保护 nix-direnv 开发环境依赖不被 GC 误清
          keep-outputs = true;
          keep-derivations = true;

          # 剩余空间低于 15G 时自动触发 GC 清理到 30G，防止大编译撑爆盘
          min-free = 15 * 1024 * 1024 * 1024;
          max-free = 30 * 1024 * 1024 * 1024;

          trusted-users = [ username ];

          substituters = [
            "https://nix-community.cachix.org"
            "https://noctalia.cachix.org"
            "https://install.determinate.systems"
          ];
          trusted-public-keys = [
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
            "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
          ];
        };

        extraOptions = ''
          !include ${config.sops.templates."nix-access-tokens.conf".path}
        '';
      };

      # 配合 nix.settings.use-cgroups，把 cgroup 子树委派给 nix-daemon 管理
      systemd.services.nix-daemon.serviceConfig.Delegate = true;

      nixpkgs = {
        config.allowUnfree = true;
        overlays = [
          # MoonBit 的工具链不在 nixpkgs 里，走 overlay 补
          inputs.moonbit-overlay.overlays.default
          # 本仓库自己打包的 dsh-TUI（nixpkgs 没有）
          (final: _prev: {
            dsh-tui = final.callPackage ../../pkgs/dsh-tui { };
          })
        ];
      };

      programs.nh = {
        enable = true;
        flake = "/home/${username}/nixos-config";
        clean = {
          enable = true;
          dates = "weekly";
          extraArgs = "--keep-since 14d --keep 10 --keep-one";
        };
      };

      # 来自 nix-index-database：`,` 后接包名即可临时运行
      programs.nix-index-database.comma.enable = true;
    };
}
