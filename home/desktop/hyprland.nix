{ inputs, ... }:

let
  hypr = inputs.hyprland-dotfiles;
in
{
  # 只软链 scheme/default.lua，保留 ~/.config/hypr/scheme/ 为可写目录，
  # 让 Caelestia 正常生成和刷新 scheme/current.lua
  xdg.configFile = {
    "hypr/hyprland.lua".source = "${hypr}/hyprland.lua";
    "hypr/variables.lua".source = "${hypr}/variables.lua";
    "hypr/hyprland".source = "${hypr}/hyprland";
    "hypr/utils".source = "${hypr}/utils";
    "hypr/scheme/default.lua".source = "${hypr}/scheme/default.lua";
  };
}
