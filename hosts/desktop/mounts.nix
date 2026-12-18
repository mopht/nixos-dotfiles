# nvme0 挂载点（/、/boot、/nix、/persist、/home、~/.cache、~/.var、~/.local/share/atuin）
# 由 hosts/desktop/disko.nix 生成；sda（~/Game、~/Music）不交由 disko 管理，在此按 PARTLABEL 挂载。
# NixPak 应用直接落在 ~/.var/app，Steam 使用 @var 内的目录 + 符号链接。
{ username, ... }:

{
  fileSystems."/home/${username}/Game" = {
    device = "/dev/disk/by-partlabel/Game";
    fsType = "btrfs";
    options = [
      "compress=zstd:1"
      "nofail"
      "noatime"
      "discard=async"
    ];
  };

  fileSystems."/home/${username}/Music" = {
    device = "/dev/disk/by-partlabel/Music";
    fsType = "btrfs";
    options = [
      "subvol=music"
      "compress=zstd"
      "noatime"
      "discard=async"
      "nofail"
    ];
  };

  # 挂载 Btrfs 顶层根（subvolid=5）供 btrbk 统一管理快照
  fileSystems."/btrfs/nvme" = {
    device = "/dev/mapper/cryptroot";
    fsType = "btrfs";
    options = [
      "subvolid=5"
      "compress=zstd"
      "noatime"
      "discard=async"
    ];
  };

  fileSystems."/btrfs/music" = {
    device = "/dev/disk/by-partlabel/Music";
    fsType = "btrfs";
    options = [
      "subvolid=5"
      "compress=zstd"
      "noatime"
      "discard=async"
      "nofail"
    ];
  };

  # btrfs subvolume create 建出来的根目录是 root:root，挂载后用户会写不进去，
  # 这里统一改成该用户。挂载失败时（nofail）也能兜底建出目录。
  systemd.tmpfiles.rules = [
    "d /btrfs/nvme/snapshots 0755 root root -"
    "d /btrfs/music/snapshots 0755 root root -"
    "d /home/${username}/.cache 0700 ${username} users -"
    "d /home/${username}/.var 0755 ${username} users -"
    "d /home/${username}/.var/steam 0755 ${username} users -"
    "d /home/${username}/.local/share/atuin 0755 ${username} users -"
    "L+ /home/${username}/.local/share/Steam - - - - /home/${username}/.var/steam"
  ];
}
