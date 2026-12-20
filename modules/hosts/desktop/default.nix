{ config, inputs, ... }:

let
  inherit (config.meta) username;
  nixos = config.flake.modules.nixos;
  hm = config.flake.modules.homeManager;
in
{
  flake.nixosConfigurations.${username} = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      nixos.host-desktop

      nixos.boot
      nixos.core
      nixos.nix
      nixos.performance
      nixos.preservation
      nixos.sops
      nixos.network
      nixos.mihomo
      nixos.pkgs
      nixos.audio
      nixos.bluetooth
      nixos.gaming
      nixos.hyprland
      nixos.fcitx5

      inputs.home-manager.nixosModules.home-manager
      {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "hm-bak";

          users.${username}.imports = [
            hm.base
            hm.caelestia
            hm.fcitx5
            hm.hyprland
            hm.mime
            hm.packages
            hm.shell
            hm.theme

            hm.browser
            hm.capture
            hm.editor
            hm.file-manager
            hm.git
            hm.mpv
            hm.music
            hm.nixpak
            hm.obs
            hm.swayimg
            hm.terminal
          ];
        };
      }
    ];
  };
}
