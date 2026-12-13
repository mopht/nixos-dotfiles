{
  config,
  inputs,
  pkgs,
  username,
  ...
}:

{
  nix = {
    registry.nixpkgs.flake = inputs.nixpkgs;

    # 构建不影响前台交互：daemon 用 batch CPU 与 idle IO 调度
    daemonCPUSchedPolicy = "batch";
    daemonIOSchedClass = "idle";

    package = pkgs.lix;

    optimise = {
      automatic = true;
      dates = [ "Sun *-*-* 20:00:00" ];
    };

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      # 保护 nix-direnv 开发环境依赖不被 GC 误清
      keep-outputs = true;
      keep-derivations = true;

      trusted-users = [ username ];

      substituters = [
        "https://nix-community.cachix.org"
        "https://noctalia.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      ];
    };

    extraOptions = ''
      !include ${config.sops.templates."nix-access-tokens.conf".path}
    '';
  };

  nixpkgs = {
    config.allowUnfree = true;
    overlays = [
      # MoonBit 的工具链不在 nixpkgs 里，走 overlay 补
      inputs.moonbit-overlay.overlays.default
      # 本仓库自己打包的 dsh-TUI（nixpkgs 没有）
      (final: prev: {
        dsh-tui = final.callPackage ../pkgs/dsh-tui { };
      })
    ];
  };

  programs.nh = {
    enable = true;
    flake = "/home/${username}/nixos-config";
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 14d --keep 10";
    };
  };

  # 来自 nix-index-database：`,` 后接包名即可临时运行
  programs.nix-index-database.comma.enable = true;
}
