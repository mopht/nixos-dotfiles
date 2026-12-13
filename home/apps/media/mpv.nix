{
  config,
  inputs,
  osConfig,
  pkgs,
  ...
}:

let
  artcnn = "${inputs.artcnn}/GLSL";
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
      # 优先在非 AVC（即 AV1、HEVC、VP9）中按排序规则选最优流；若老视频仅有 AVC 则自动回退，防止播放报错
      ytdl-format = "bestvideo[vcodec!^=avc]+bestaudio/bestvideo+bestaudio/best";
      # 在剩余的 AV1 / HEVC / VP9 轨道中：分辨率最高 -> 优先 SDR（防泛白） -> 码率（tbr）最高
      ytdl-raw-options = ''cookies-from-browser=firefox:${config.home.homeDirectory}/.config/zen/${config.programs.zen-browser.profiles.default.path},format-sort="res,hdr:sdr,tbr,vcodec:av01:vp9:hevc:h264"'';
      target-colorspace-hint = false;
      autocreate-playlist = "filter";
      save-position-on-quit = true;
      force-window = "immediate";

      profile = "high-quality";
      hwdec = "vaapi";
      vo = "gpu-next";
      gpu-context = "waylandvk";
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
      UP = "no-osd add volume 5; script-message-to uosc flash-elements volume";
      DOWN = "no-osd add volume -5; script-message-to uosc flash-elements volume";
      WHEEL_UP = "no-osd add volume 2; script-message-to uosc flash-elements volume";
      WHEEL_DOWN = "no-osd add volume -2; script-message-to uosc flash-elements volume";
      m = "no-osd cycle mute; script-message-to uosc flash-elements volume";
      d = "cycle sub-visibility";
      c = "cycle sub";
      "[" = "playlist-prev";
      "]" = "playlist-next";
      z = "set speed 1.0";

      "Ctrl+1" =
        ''no-osd change-list glsl-shaders set "${artcnn}/ArtCNN_C4F16.glsl"; show-text "ArtCNN: C4F16 (Fast)"'';
      "Ctrl+2" =
        ''no-osd change-list glsl-shaders set "${artcnn}/ArtCNN_C4F16_DN.glsl"; show-text "ArtCNN: C4F16 Denoise"'';
      "Ctrl+3" =
        ''no-osd change-list glsl-shaders set "${artcnn}/ArtCNN_C4F16_DS.glsl"; show-text "ArtCNN: C4F16 Desharpen"'';
      "Ctrl+5" =
        ''no-osd change-list glsl-shaders set "${artcnn}/ArtCNN_C4F32.glsl"; show-text "ArtCNN: C4F32 (HQ)"'';
      "Ctrl+6" =
        ''no-osd change-list glsl-shaders set "${artcnn}/ArtCNN_C4F32_DN.glsl"; show-text "ArtCNN: C4F32 HQ Denoise"'';
      "Ctrl+7" =
        ''no-osd change-list glsl-shaders set "${artcnn}/ArtCNN_C4F32_DS.glsl"; show-text "ArtCNN: C4F32 HQ Desharpen"'';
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
}
