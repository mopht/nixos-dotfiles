{ pkgs, ... }:

{
  home.packages = with pkgs; [
    neovim
    neovide
    tree-sitter
    tree-sitter-grammars.tree-sitter-koka
    lua-language-server

    lazyjj
    jujutsu

    # 图像/文档处理脚本用
    (python3.withPackages (
      ps: with ps; [
        python-pptx
        pyzmq
        rawpy
        pillow-heif
        pillow
        pyvips
      ]
    ))
  ];
}
