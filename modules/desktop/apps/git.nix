{ config, ... }:

let
  inherit (config.meta) username;
in
{
  flake.modules.homeManager.git =
    { config, osConfig, ... }:
    {
      programs.git = {
        enable = true;
        settings = {
          user.name = username;
          include.path = osConfig.sops.templates."user-email.toml".path;
          init.defaultBranch = "main";
          pull.rebase = true;
          push.autoSetupRemote = true;
          fetch.prune = true;
          diff.algorithm = "histogram";
          rebase.autoStash = true;
          rerere.enable = true;
          merge.conflictStyle = "zdiff3";
        };
      };

      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = true;
      };

      programs.difftastic = {
        enable = true;
        git.enable = true;
      };

      programs.jujutsu = {
        enable = true;
        settings = {
          user.name = username;
          ui = {
            default-command = "log";
            diff-formatter = [
              "difft"
              "--color=always"
              "$left"
              "$right"
            ];
          };
        };
      };

      xdg.configFile."jj/conf.d/email.toml".source =
        config.lib.file.mkOutOfStoreSymlink
          osConfig.sops.templates."user-email.toml".path;

      programs.lazygit.enable = true;
    };
}
