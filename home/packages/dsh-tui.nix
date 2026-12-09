{
  config,
  lib,
  pkgs,
  ...
}:

let
  profile = "${pkgs.dsh-tui}/share/dsh-tui-profile";
  profileDir = "${config.home.homeDirectory}/.dsh/profiles/dsh-tui";
  marker = "${config.home.homeDirectory}/.dsh/profiles/.dsh-tui.nix-store";
in
{
  home.packages = [ pkgs.dsh-tui ];

  # dsh 每次启动都会重写 profile 的 cordis.yml，而且模块解析要求 profile 目录是
  # 真实路径（整目录软链到 store 会让 @deepseek-ai/* 的解析失效），所以这里在
  # 代际切换时用 reflink 复制一份可写 profile，版本变了才重新复制。
  home.activation.dsh-tui-profile = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    profile_dir="${profileDir}"
    marker="${marker}"
    want="${profile}"

    if [ ! -f "$marker" ] || [ "$(cat "$marker")" != "$want" ]; then
      rm -rf "$profile_dir"
      mkdir -p "$profile_dir"
      cp -a --reflink=auto "$want"/. "$profile_dir"/
      chmod -R u+w "$profile_dir"
      printf '%s\n' "$want" > "$marker"
    fi
  '';
}
