{ config, inputs, ... }:

let
  inherit (config.meta) username;
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.nixosConfigurations.${username} = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      # 本机专属（boot / disko / gpu / hardware / mounts / performance / preservation / specialisations / storage）
      nixos.host-desktop

      # 核心系统切面
      nixos.core
      nixos.nix
      nixos.sops
      nixos.network
      nixos.mihomo
      nixos.pkgs
      nixos.audio
      nixos.bluetooth
      nixos.gaming

      # 桌面系统切面
      nixos.hyprland
      nixos.fcitx5

      # Home Manager 用户切面
      inputs.home-manager.nixosModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "hm-bak";

          users.${username}.imports = [
            hm.base
            hm.hyprland
            hm.fcitx5
            hm.caelestia
            hm.theme
            hm.mime
            hm.shell
            hm.packages

            hm.browser
            hm.editor
            hm.file-manager
            hm.git
            hm.nixpak
            hm.terminal
            hm.mpv
            hm.music
            hm.obs
            hm.swayimg
          ];
        };
      }
    ];
  };
}
