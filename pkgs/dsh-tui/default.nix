{
  lib,
  stdenv,
  fetchPnpmDeps,
  pnpm_11,
  pnpmConfigHook,
  nodejs_24,
  deepseek-harness,
  makeWrapper,
}:

# dsh-TUI 是 DSH 的第三方 profile bundle，官方安装流程是 `dsh plugin` 用 pnpm
# 把它装进 $DSH_HOME/profiles/dsh-tui（nodeLinker: hoisted、autoInstallPeers: false）。
# 这里用同一套 pnpm 设置把依赖树装好，产出一份只读 profile，再由 Home Manager
# 把不可变条目软链到 ~/.dsh/profiles/dsh-tui。
let
  profile = "share/dsh-tui-profile";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dsh-tui";
  version = "0.20.2";

  # profile 清单（package.json / pnpm-lock.yaml / pnpm-workspace.yaml / cordis*.yml）
  src = ./profile;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 4;
    hash = "sha256-besWFCcA8CFF5b5znAvozCqccsNF6z6rTiPGFvuQR1A=";
  };

  nativeBuildInputs = [
    nodejs_24
    pnpm_11
    pnpmConfigHook
    makeWrapper
  ];

  strictDeps = true;

  # 包在 npm 上已是编译产物，不需要跑仓库里的 tsc/tsdown
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/${profile}
    cp package.json pnpm-lock.yaml pnpm-workspace.yaml cordis.yml cordis.patch.yml \
      $out/${profile}/
    cp -a node_modules $out/${profile}/node_modules

    # 启动器要求从 profile 内那份 bin 启动（realpath 判定 runningInsideProfile）
    mkdir -p $out/bin
    makeWrapper ${nodejs_24}/bin/node \
      $out/bin/dsh-tui \
      --add-flags "$out/${profile}/node_modules/@deepseek-harness-tui/dsh-tui/bin/dsh-tui.js" \
      --prefix PATH : ${
        lib.makeBinPath [
          nodejs_24
          pnpm_11
          deepseek-harness
        ]
      }
    ln -s dsh-tui $out/bin/dst

    runHook postInstall
  '';

  meta = {
    description = "Terminal UI for DeepSeek Harness (third-party profile bundle)";
    homepage = "https://github.com/ccch1mneyyy/dsh-TUI";
    license = lib.licenses.mit;
    mainProgram = "dsh-tui";
    platforms = lib.platforms.linux;
  };
})
