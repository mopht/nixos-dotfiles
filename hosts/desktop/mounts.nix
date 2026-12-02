# 挂载点（/、/home、/boot、~/Game、~/Music、~/.cache、Steam/Flatpak/QQ 数据）
# 全部由 hosts/desktop/disko.nix 里的 disko 配置生成，这里只保留 tmpfiles 规则。
{ username, ... }:

{
  # btrfs subvolume create 建出来的根目录是 root:root，挂载后用户会写不进去，
  # 这里统一改成该用户。挂载失败时（nofail）也能兜底建出目录。
  systemd.tmpfiles.rules = [
    "d /home/${username}/.cache 0700 ${username} users -"
    "d /home/${username}/.local/share/Steam 0755 ${username} users -"
    "d /home/${username}/.local/share/flatpak 0755 ${username} users -"
    "d /home/${username}/.var 0755 ${username} users -"
    "d /home/${username}/.config/QQ 0700 ${username} users -"
  ];
}
