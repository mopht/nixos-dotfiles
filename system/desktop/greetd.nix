{ pkgs, username, ... }:

{
  # Keyring 由 PAM 在会话建立时解锁；greetd 的 initial_session 自动登录走不到这一步，
  # 需要 keyring 的应用会自己弹一次解锁
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "uwsm start hyprland-uwsm.desktop";
        user = username;
      };
      default_session = {
        command = "${pkgs.greetd}/bin/agreety --cmd 'uwsm start hyprland-uwsm.desktop'";
        user = "greeter";
      };
    };
  };
}
