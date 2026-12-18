{ inputs, ... }:

{
  flake.modules.homeManager.browser =
    { lib, pkgs, ... }:
    let
      mkExtension = slug: {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      };
    in
    {
      imports = [
        inputs.zen-browser.homeModules.beta
      ];

      programs.zen-browser = {
        enable = true;

        nativeMessagingHosts = [
          pkgs.ff2mpv-rust
        ];

        policies = {
          DisableTelemetry = true;
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DisableAppUpdate = true;
          OfferToSaveLogins = false;
          PasswordManagerEnabled = false;

          ExtensionSettings = lib.mapAttrs (_: mkExtension) {
            "adguardadblocker@adguard.com" = "adguard-adblocker";
            "{7e307fde-371b-495e-b65f-e1b637953867}" =
              "b2y-youtube-%E5%90%8C%E6%AD%A5%E6%98%BE%E7%A4%BA-bilibili-%E5%BC%B9%E5%B9%95";
            "addon@celeus.cn" = "bewlycat";
            "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
            "ff2mpv@yossarian.net" = "ff2mpv";
            "{6833a9cb-d329-4d96-a062-76b1b663cd2c}" = "imagus-mod";
            "{646d57f4-d65c-4f0d-8e80-5800b92cfdaa}" = "pakkujs";
            "firefox@tampermonkey.net" = "tampermonkey";
            "{91aa3897-2634-4a8a-9092-279db23a7689}" = "zen-internet";
          };
        };

        profiles.default = {
          id = 0;
          name = "default";
          isDefault = true;

          settings = {
            "browser.tabs.allow_transparent_browser" = true;

            "widget.wayland.fractional-scale.enabled" = true;
            "widget.use-xdg-desktop-portal.file-picker" = 1;
            "zen.widget.linux.transparency" = true;
            "media.ffmpeg.vaapi.enabled" = true;
            "media.hardware-video-decoding.force-enabled" = true;
            "gfx.webrender.all" = true;

            "browser.aboutConfig.showWarning" = false;
            "toolkit.telemetry.enabled" = false;
            "toolkit.telemetry.unified" = false;
            "datareporting.healthreport.uploadEnabled" = false;
            "browser.newtabpage.activity-stream.feeds.telemetry" = false;

            "browser.tabs.warnOnClose" = false;
            "general.autoScroll" = true;
            "layout.css.devPixelsPerPx" = "-1.0";

            "zen.view.compact.hide-tabbar" = true;
            "zen.view.compact.hide-toolbar" = true;
            "zen.workspaces.continue-where-left-off" = true;
          };

          containersForce = true;
          containers = {
            Personal = {
              id = 1;
              color = "blue";
              icon = "fingerprint";
            };
            Dev = {
              id = 2;
              color = "green";
              icon = "briefcase";
            };
            Media = {
              id = 3;
              color = "pink";
              icon = "chill";
            };
          };

          search = {
            force = true;
            default = "Google";
            engines = {
              "Nix Packages" = {
                urls = [
                  {
                    template = "https://search.nixos.org/packages";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                definedAliases = [ "@nix" ];
              };

              "NixOS Options" = {
                urls = [
                  {
                    template = "https://search.nixos.org/options";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                definedAliases = [ "@opt" ];
              };

              "GitHub" = {
                urls = [
                  {
                    template = "https://github.com/search";
                    params = [
                      {
                        name = "q";
                        value = "{searchTerms}";
                      }
                      {
                        name = "type";
                        value = "code";
                      }
                    ];
                  }
                ];
                definedAliases = [ "@gh" ];
              };

              "Bilibili" = {
                urls = [ { template = "https://search.bilibili.com/all?keyword={searchTerms}"; } ];
                definedAliases = [ "@b" ];
              };

              "Bing".metaData.hidden = true;
              "eBay".metaData.hidden = true;
            };
          };
        };
      };
    };
}
