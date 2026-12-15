_:

{
  services.udisks2.enable = true;
  services.fwupd.enable = true;
  services.upower.enable = true;

  # SMART 告警只走 wall 的话，Hyprland 占着 VT，写了也没人看得见；
  # 改走 systembus-notify 转发成桌面通知（这个开关会顺带拉起用户级 daemon）
  services.smartd = {
    enable = true;
    # 每天 02:00 短检、每周六 03:00 长检，温度波动 >=4°C 或 >=45°C 记录日志、>=55°C 弹桌面告警
    defaults.monitored = "-a -o on -S on -s (S/../.././02|L/../../6/03) -W 4,45,55";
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
