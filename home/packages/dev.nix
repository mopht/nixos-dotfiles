{ pkgs, ... }:

{
  home.packages = with pkgs; [
    neovim
    neovide
    tree-sitter
    tree-sitter-grammars.tree-sitter-koka
    lua-language-server

    lazyjj
  ];
}
