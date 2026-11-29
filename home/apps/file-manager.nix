{ ... }:

{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
    enableNushellIntegration = true;
    enableFishIntegration = true;

    settings = {
      mgr = {
        show_hidden = true;
        show_symlink = true;
        sort_by = "natural";
        sort_dir_first = true;
        linemode = "mtime";
        ratio = [
          1
          3
          4
        ];
        scrolloff = 5;
      };

      preview = {
        tab_size = 2;
        image_filter = "catmull-rom";
        image_quality = 90;
      };
    };

    # 默认 arrow next/prev 会绕回；改用 offset 步进，到首尾停住
    keymap = {
      mgr.prepend_keymap = [
        {
          on = "j";
          run = "arrow 1";
          desc = "Next file";
        }
        {
          on = "k";
          run = "arrow -1";
          desc = "Previous file";
        }
        {
          on = "<Down>";
          run = "arrow 1";
          desc = "Next file";
        }
        {
          on = "<Up>";
          run = "arrow -1";
          desc = "Previous file";
        }
      ];
    };

    # catppuccin-frappe 配色，只覆盖文件类型与少量高亮，其余沿用默认主题
    theme = {
      mgr = {
        cwd = {
          fg = "#babbf1";
          bold = true;
        };
        find_keyword = {
          fg = "#303446";
          bg = "#e5c890";
        };
      };

      filetype.rules = [
        {
          mime = "**/image/*";
          fg = "#81c8be";
        }
        {
          mime = "**/video/*";
          fg = "#e78284";
        }
        {
          mime = "**/audio/*";
          fg = "#e5c890";
        }
        {
          mime = "**/application/{pdf,doc,rtf}";
          fg = "#ef9f76";
        }
        {
          mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
          fg = "#e5c890";
        }
        {
          mime = "vfs/{absent,stale}";
          fg = "#737994";
        }
        {
          url = "*";
          is = "orphan";
          fg = "#e78284";
        }
        {
          url = "*";
          is = "exec";
          fg = "#a6d189";
        }
        {
          url = "*/";
          fg = "#8caaee";
          bold = true;
        }
      ];
    };
  };

  programs.superfile = {
    enable = true;

    settings = {
      skin = "default";
      show_hidden = true;
      show_icons = true;
      theme = "catppuccin-frappe";
      default_sort_type = 0;
      transparent_background = true;
      ignore_missing_fields = true;
    };
  };
}
