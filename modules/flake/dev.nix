_:

{
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;

      packages.dsh-tui = pkgs.callPackage ../../pkgs/dsh-tui { };

      devShells.default = pkgs.mkShell {
        packages = with pkgs; [
          nixd
          nixfmt-tree
          deadnix
          statix
          sops
          age
          nh
          nix-tree
          nix-diff
        ];
      };
    };
}
