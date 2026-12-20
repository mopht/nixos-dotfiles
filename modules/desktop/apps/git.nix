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
          core.quotepath = false;
          branch.sort = "-committerdate";
          pull.rebase = true;
          push.autoSetupRemote = true;
          fetch.prune = true;
          diff.algorithm = "histogram";
          rebase.autoStash = true;
          rerere.enable = true;
          merge.conflictStyle = "zdiff3";
          gpg.format = "ssh";
          user.signingkey = "~/.ssh/id_ed25519.pub";
          commit.gpgsign = true;
          tag.gpgsign = true;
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
          signing = {
            behavior = "own";
            backend = "ssh";
            key = "~/.ssh/id_ed25519.pub";
          };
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
