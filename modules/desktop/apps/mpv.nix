_:

{
  flake.modules.homeManager.mpv =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      mkShaders =
        shaders:
        lib.concatStringsSep ":" (
          map (s: "${pkgs.anime4k}/${s}.glsl") ([ "Anime4K_Clamp_Highlights" ] ++ shaders)
        );

      mkShaderBind =
        label: shaders:
        ''no-osd change-list glsl-shaders set "${mkShaders shaders}"; show-text "Anime4K: 720p->1080p (${label})"'';

      uoscVolume = cmd: "no-osd ${cmd}; script-message-to uosc flash-elements volume";
    in
    {
      programs.mpv = {
        enable = true;
        scripts = with pkgs.mpvScripts; [
          memo
          uosc
          quality-menu
          thumbfast
          evafast

          mpv-playlistmanager
          mpris
          uosc-danmaku

          reload
          smartskip
        ];

        config = {
          ytdl-format = "bestvideo[vcodec!^=avc]+bestaudio/bestvideo+bestaudio/best";
          ytdl-raw-options = ''cookies-from-browser=firefox:${config.home.homeDirectory}/.config/zen/${config.programs.zen-browser.profiles.default.path},format-sort="res,hdr:sdr,tbr,vcodec:av01:vp9:hevc:h264"'';
          target-colorspace-hint = false;
          autocreate-playlist = "filter";
          save-position-on-quit = true;
          keep-open = true;
          force-window = "immediate";
          screenshot-directory = "${config.home.homeDirectory}/Pictures/Screenshots/mpv";
          screenshot-format = "png";

          profile = "high-quality";
          hwdec = "vaapi";
          vo = "gpu-next";
          gpu-context = "waylandvk";
          gpu-shader-cache = true;
          gpu-shader-cache-dir = "${config.xdg.cacheHome}/mpv/shaders";
          tscale = "oversample";
          video-sync = "display-resample";
          gpu-api = "vulkan";
          interpolation = true;

          prefetch-playlist = true;
          demuxer-max-bytes = "1000M";
          demuxer-max-back-bytes = "300M";
          osc = false;
          osd-bar = false;
          border = false;
        };

        bindings = {
          MBTN_LEFT = "cycle pause";
          w = "cycle window-maximized";
          t = "cycle border";
          UP = uoscVolume "add volume 5";
          DOWN = uoscVolume "add volume -5";
          WHEEL_UP = uoscVolume "add volume 2";
          WHEEL_DOWN = uoscVolume "add volume -2";
          m = uoscVolume "cycle mute";
          d = "cycle sub-visibility";
          c = "cycle sub";
          "[" = "playlist-prev";
          "]" = "playlist-next";
          z = "set speed 1.0";

          "Ctrl+1" = mkShaderBind "L Balanced" [
            "Anime4K_Restore_CNN_M"
            "Anime4K_Upscale_CNN_x2_L"
          ];
          "Ctrl+2" = mkShaderBind "L Ultra Sharp" [
            "Anime4K_Restore_CNN_M"
            "Anime4K_Thin_HQ"
            "Anime4K_Darken_HQ"
            "Anime4K_Upscale_CNN_x2_L"
          ];
          "Ctrl+3" = mkShaderBind "L Denoise" [
            "Anime4K_Upscale_Denoise_CNN_x2_L"
          ];
          "Ctrl+5" = mkShaderBind "VL Balanced" [
            "Anime4K_Restore_CNN_L"
            "Anime4K_Upscale_CNN_x2_VL"
          ];
          "Ctrl+6" = mkShaderBind "VL Ultra Sharp" [
            "Anime4K_Restore_CNN_L"
            "Anime4K_Thin_HQ"
            "Anime4K_Darken_HQ"
            "Anime4K_Upscale_CNN_x2_VL"
          ];
          "Ctrl+7" = mkShaderBind "VL Denoise" [
            "Anime4K_Upscale_Denoise_CNN_x2_VL"
          ];
          "Ctrl+0" = ''no-osd change-list glsl-shaders clr ""; show-text "GLSL Shaders: Cleared"'';
        };

        scriptOpts.playlistmanager = {
          resolve_url_titles = true;
          resolve_title_timeout = 15;
        };

        scriptOpts.uosc = {
          timeline_style = "bar";
          progress = "always";
          progress_size = 2;
          refine = "text";
        };

        scriptOpts.uosc_danmaku = {
          api_server = "https://danmaku-api.152468.xyz";
          auto_load = true;
          autoload_for_url = true;

          opacity = 1;
          vf_fps = true;
          fps = "164.99899";

          merge_tolerance = 1;
          scrolltime = 15;
          fixtime = 8;
          fontname = "sans-serif";
          fontsize = 32;
          bold = false;
          displayarea = 1;
          outline = 1;

          blacklist_path = osConfig.sops.secrets.danmaku-filter.path;
        };

        scriptOpts.ytdl_hook.all_formats = false;
        scriptOpts.quality-menu.fetch_formats = true;
      };
    };
}
