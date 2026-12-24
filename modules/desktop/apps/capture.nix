_:

{
  flake.modules.homeManager.capture =
    { config, pkgs, ... }:
    let
      ocrTesseract = pkgs.tesseract.override {
        enableLanguages = [
          "eng"
          "chi_sim"
          "jpn"
        ];
      };
    in
    {
      programs.satty = {
        enable = true;
        settings = {
          general = {
            early-exit = true;
            initial-tool = "brush";
            copy-command = "wl-copy";
            output-filename = "${config.home.homeDirectory}/Pictures/Screenshots/satty-%Y%m%d-%H%M%S.png";
            save-after-copy = false;
            notification-thumbnail = "app-icon";
          };
          font.family = "Maple Mono NF CN";
        };
      };

      home.packages = with pkgs; [
        grim
        slurp
        ocrTesseract
        wl-screenrec
        (writers.writeNuBin "screenshot-region" ''
          let res = (^${slurp}/bin/slurp | complete)
          if $res.exit_code != 0 { return }
          let region = ($res.stdout | str trim)
          ^${grim}/bin/grim -g $region - | ^${satty}/bin/satty --filename -
        '')
        (writers.writeNuBin "screenshot-full" ''
          ^${grim}/bin/grim - | ^${satty}/bin/satty --filename -
        '')
        (writers.writeNuBin "screenshot-ocr" ''
          let res = (^${slurp}/bin/slurp | complete)
          if $res.exit_code != 0 { return }
          let region = ($res.stdout | str trim)
          let text = (
            ^${grim}/bin/grim -g $region -
            | ^${ocrTesseract}/bin/tesseract - - -l chi_sim+eng+jpn err> /dev/null
            | lines
            | where { ($in | str trim) != "" }
            | str join "\n"
          )
          if ($text | is-not-empty) {
            $text | ^${wl-clipboard}/bin/wl-copy
            ^${libnotify}/bin/notify-send -a OCR 已复制到剪贴板 $text
          } else {
            ^${libnotify}/bin/notify-send -a OCR 未识别到文字
          }
        '')
        (writers.writeNuBin "screenrec-toggle" ''
          def main [mode?: string] {
            if (^${procps}/bin/pkill -INT -x wl-screenrec | complete).exit_code == 0 {
              ^${libnotify}/bin/notify-send -a wl-screenrec 录屏已停止 "文件保存在 ~/Videos/Recordings"
              return
            }

            let out_dir = ($env.HOME | path join Videos Recordings)
            mkdir $out_dir
            let out_file = ($out_dir | path join $"(date now | format date '%Y-%m-%d_%H-%M-%S').mp4")

            mut args = [--codec hevc -f $out_file]
            if $mode == "region" {
              let res = (^${slurp}/bin/slurp | complete)
              if $res.exit_code != 0 { return }
              $args = ([-g ($res.stdout | str trim)] ++ $args)
            }

            ^${libnotify}/bin/notify-send -a wl-screenrec 开始录屏 ($out_file | path basename)
            exec ${wl-screenrec}/bin/wl-screenrec ...$args
          }
        '')
      ];
    };
}
