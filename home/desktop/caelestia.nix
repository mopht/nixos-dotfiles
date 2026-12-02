{ ... }:

{
  programs.caelestia = {
    enable = true;
    cli.enable = true;
    settings = {
      bar.tray.compact = true;
      bar.tray.recolour = true;
      services.clockFormat = "TwentyFourHour";
      services.weatherUnits = "Celsius";
      services.sensorUnits = "Celsius";
      services.weatherLocation = "shanwei";
      launcher.enableDangerousActions = true;
      paths.wallpaperDir = "~/Pictures/Wallpapers";
    };
  };

  services.hyprsunset = {
    enable = true;
    settings.profile = [
      {
        time = "07:00";
        identity = true;
      }
      {
        time = "18:30";
        temperature = 3500;
      }
    ];
  };
}
