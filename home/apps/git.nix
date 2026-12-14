{ osConfig, username, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = username;
      include.path = osConfig.sops.secrets.git-email.path;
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

  programs.lazygit.enable = true;
}
