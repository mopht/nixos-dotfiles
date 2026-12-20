_:

{
  flake.modules.nixos.pkgs =
    { pkgs, ... }:
    {
      programs.appimage.enable = true;
      programs.appimage.binfmt = true;

      environment.systemPackages = with pkgs; [
        material-symbols
        git
      ];
    };
}
