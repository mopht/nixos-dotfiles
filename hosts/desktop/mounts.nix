# 挂载点（/、/home、/boot、~/Game、~/Music、~/.cache、~/.var、~/.local/share/atuin）
# 全部由 hosts/desktop/disko.nix 里的 disko 配置生成；Steam/Flatpak/QQ 使用
# @var 内的目录 + 符号链接，只保留一个应用数据子卷。
{ username, ... }:

{
  # btrfs subvolume create 建出来的根目录是 root:root，挂载后用户会写不进去，
  # 这里统一改成该用户。挂载失败时（nofail）也能兜底建出目录。
  systemd.tmpfiles.rules = [
    "d /home/${username}/.cache 0700 ${username} users -"
    "d /home/${username}/.var 0755 ${username} users -"
    "d /home/${username}/.var/steam 0755 ${username} users -"
    "d /home/${username}/.var/flatpak 0755 ${username} users -"
    "d /home/${username}/.var/qq-config 0700 ${username} users -"
    "d /home/${username}/.local/share/atuin 0755 ${username} users -"
    "L+ /home/${username}/.local/share/Steam - - - - /home/${username}/.var/steam"
    "L+ /home/${username}/.local/share/flatpak - - - - /home/${username}/.var/flatpak"
    "L+ /home/${username}/.config/QQ - - - - /home/${username}/.var/qq-config"
  ];
}
