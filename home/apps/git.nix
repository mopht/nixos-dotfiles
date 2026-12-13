{ osConfig, username, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = username;
      include.path = osConfig.sops.secrets.git-email.path;
      init.defaultBranch = "main";
      pull.rebase = true;
      rebase.autoStash = true;
      rerere.enable = true;
      merge.conflictStyle = "zdiff3";
    };
  };

  programs.difftastic = {
    enable = true;
    git.enable = true;
  };

  programs.lazygit.enable = true;
}
