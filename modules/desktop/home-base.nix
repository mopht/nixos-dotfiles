{ config, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.homeManager.base =
    { config, ... }:
    {
      home.username = username;
      home.homeDirectory = "/home/${username}";
      home.stateVersion = "26.11";

      home.sessionVariables = {
        CARGO_HOME = "${config.xdg.cacheHome}/cargo";
        HISTFILE = "${config.xdg.stateHome}/bash/history";
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*" = {
          ControlMaster = "auto";
          ControlPath = "/run/user/%i/ssh-%C";
          ControlPersist = "10m";
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          AddKeysToAgent = "yes";
        };
      };

      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };

      manual.manpages.enable = false;
    };
}
