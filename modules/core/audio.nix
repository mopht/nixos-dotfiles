_:

{
  flake.modules.nixos.audio = {
    security.rtkit.enable = true;

    services.power-profiles-daemon.enable = true;

    services.pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      wireplumber.enable = true;
      wireplumber.extraConfig."51-bluez" = {
        "monitor.bluez.properties" = {
          "bluez5.enable-msbc" = true;
          "bluez5.enable-hw-volume" = true;
          "bluez5.codecs" = [
            "sbc"
            "sbc_xq"
            "aac"
            "ldac"
            "aptx"
            "aptx_hd"
          ];
          "bluez5.roles" = [
            "hfp_hf"
            "hfp_ag"
            "a2dp_sink"
            "a2dp_source"
          ];
        };
      };
    };
  };
}
