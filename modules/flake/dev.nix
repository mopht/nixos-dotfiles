_:

{
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;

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
