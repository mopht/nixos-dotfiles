{ config, ... }:

{
  # Caelestia 原生用户模板：scheme 变化时展开到 state 下，Fcitx5 主题目录软链指向它
  home.file.".config/caelestia/templates/fcitx5-theme.conf".source =
    ./fcitx5/caelestia-fcitx5-theme.conf;

  xdg.dataFile."fcitx5/themes/caelestia/theme.conf".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.local/state/caelestia/theme/fcitx5-theme.conf";

  xdg.configFile."fcitx5/profile" = {
    source = ./fcitx5/profile;
    force = true;
  };

  xdg.configFile."fcitx5/conf/classicui.conf" = {
    force = true;
    text = ''
      Font="Maple Mono NF CN 10"
      MenuFont="Maple Mono NF CN 10"
      TrayFont="Maple Mono NF CN ExtraBold Extra-Bold 10"
      Theme=caelestia
      DarkTheme=caelestia
      UseDarkTheme=True
      EnableFractionalScale=True
    '';
  };

  xdg.dataFile."fcitx5/rime/default.custom.yaml" = {
    source = ./fcitx5/default.custom.yaml;
    force = true;
  };
}
