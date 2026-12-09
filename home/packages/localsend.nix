{ lib, pkgs, ... }:

let
  # 上游 nixpkgs 的 dartFixupHook 与 localsend 包装脚本把 LD_LIBRARY_PATH 拼坏了
  # （包含字面双引号和未展开的 $out），用 symlinkJoin 外包一层补齐运行库路径，
  # 避免触发 Flutter/Rust 源码重编；上游修复后可改回直接用 localsend。
  localsendWrapped = pkgs.symlinkJoin {
    name = "localsend-wrapped-${pkgs.localsend.version}";
    paths = [ pkgs.localsend ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm "$out/bin/localsend_app"
      makeWrapper "${pkgs.localsend}/bin/localsend_app" "$out/bin/localsend_app" \
        --inherit-argv0 \
        --prefix LD_LIBRARY_PATH : "${
          lib.makeLibraryPath [ pkgs.zlib ]
        }:${pkgs.localsend}/app/localsend/lib"
    '';
    inherit (pkgs.localsend) meta;
  };
in
{
  home.packages = [ localsendWrapped ];
}
