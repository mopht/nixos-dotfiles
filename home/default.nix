{
  config,
  inputs,
  username,
  ...
}:

{
  imports = [
    inputs.caelestia-shell.homeManagerModules.default
    inputs.luciole.homeModules.default
    inputs.zen-browser.homeModules.beta

    ./apps/browser.nix
    ./apps/editor.nix
    ./apps/file-manager.nix
    ./apps/git.nix
    ./apps/media
    ./apps/nixpak.nix
    ./apps/terminal.nix

    ./desktop/caelestia.nix
    ./desktop/fcitx5.nix
    ./desktop/hyprland.nix
    ./desktop/mime.nix
    ./desktop/theme.nix

    ./packages
    ./services.nix
    ./shell
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

  home.sessionVariables = {
    CARGO_HOME = "${config.xdg.cacheHome}/cargo";
    HISTFILE = "${config.xdg.stateHome}/bash/history";
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };

  manual.manpages.enable = false;
}
