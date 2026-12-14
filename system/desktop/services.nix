_:

{
  services.udisks2.enable = true;
  services.fwupd.enable = true;
  services.upower.enable = true;

  # colord.service 声明了 ConfigurationDirectory=colord，只读 /etc 下需预留目录
  environment.etc."colord/.keep".text = "";

  # SMART 告警只走 wall 的话，Hyprland 占着 VT，写了也没人看得见；
  # 改走 systembus-notify 转发成桌面通知（这个开关会顺带拉起用户级 daemon）
  services.smartd = {
    enable = true;
    notifications = {
      systembus-notify.enable = true;

      # wall 不能关：smartd 模块只在 mail/wall/x11 任一开启时才生成
      # `-M exec` 通知脚本，只开 systembus-notify 的话脚本压根不会被调用（上游的坑）
      wall.enable = true;
    };
  };

  services.sunshine = {
    enable = true;
    autoStart = false;
    openFirewall = true;
  };
}
