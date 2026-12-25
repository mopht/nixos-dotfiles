_:

{
  flake.modules.nixos.mihomo =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      mihomoStateDir = "/var/lib/mihomo-sub";
      mihomoFetchedFile = "${mihomoStateDir}/fetched.yaml";
      mihomoConfigFile = "${mihomoStateDir}/config.yaml";

      mihomoOverride = (pkgs.formats.yaml { }).generate "mihomo-override.yaml" {
        mixed-port = 7890;
        allow-lan = false;
        mode = "rule";
        log-level = "warning";
        ipv6 = true;
        unified-delay = true;
        tcp-concurrent = true;
        find-process-mode = "strict";
        external-controller = "127.0.0.1:9097";

        profile = {
          store-selected = true;
          store-fake-ip = true;
        };

        geodata-mode = true;
        geox-url = {
          geoip = "https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geoip.dat";
          geosite = "https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/geosite.dat";
          mmdb = "https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/country.mmdb";
        };

        tun = {
          enable = true;
          device = "Meta";
          stack = "mixed";
          auto-route = true;
          auto-detect-interface = true;
          strict-route = false;
          dns-hijack = [
            "any:53"
            "tcp://any:53"
          ];
        };

        sniffer = {
          enable = true;
          force-dns-mapping = true;
          parse-pure-ip = true;
          override-destination = false;
          sniff = {
            HTTP = {
              ports = [
                80
                "8080-8880"
              ];
              override-destination = true;
            };
            TLS.ports = [
              443
              8443
            ];
            QUIC.ports = [
              443
              8443
            ];
          };
          skip-domain = [
            "+.lan"
            "+.local"
            "+.home.arpa"
            "Mijia Cloud"
            "+.bilivideo.com"
            "+.bilivideo.cn"
          ];
        };

        dns = {
          enable = true;
          listen = "127.0.0.1:1053";
          ipv6 = true;
          enhanced-mode = "fake-ip";
          fake-ip-range = "198.18.0.1/16";
          use-hosts = true;
          respect-rules = true;

          default-nameserver = [
            "223.5.5.5"
            "119.29.29.29"
          ];

          proxy-server-nameserver = [
            "223.5.5.5"
            "119.29.29.29"
            "https://dns.alidns.com/dns-query"
          ];

          nameserver-policy = {
            "geosite:cn,private" = [
              "223.5.5.5"
              "119.29.29.29"
              "https://dns.alidns.com/dns-query"
              "https://doh.pub/dns-query"
            ];
          };

          nameserver = [
            "https://1.1.1.1/dns-query"
            "https://8.8.8.8/dns-query"
          ];

          fake-ip-filter = [
            "*.lan"
            "*.local"
            "*.localhost"
            "*.home.arpa"
            "router.asus.com"
            "+.msftconnecttest.com"
            "+.msftncsi.com"
            "localhost.ptlogin2.qq.com"
            "+.stun.*.*"
            "+.stun.*.*.*"
            "+.bilivideo.com"
            "+.bilivideo.cn"
            "+.pool.ntp.org"
            "time.cloudflare.com"
            "ntp.aliyun.com"
            "time1.cloud.tencent.com"
            "geosite:private"
          ];
        };
      };

      mihomoMerge = pkgs.writers.writeNuBin "mihomo-sub-merge" ''
        ^${pkgs.coreutils}/bin/install -d -m 0700 "${mihomoStateDir}"
        if not ("${mihomoFetchedFile}" | path exists) or (ls "${mihomoFetchedFile}" | first | get size) == 0B {
          error make { msg: "fetched mihomo config is missing or empty" }
        }

        let secret = (open --raw "${config.sops.secrets.mihomo-secret.path}" | str trim)
        if ($secret | is-empty) {
          error make { msg: "mihomo-secret is empty" }
        }

        let content = (
          open --raw "${mihomoFetchedFile}"
          | from yaml
          | reject -o port socks-port redir-port tproxy-port secret external-ui dns sniffer tun profile geox-url
          | merge (open --raw "${mihomoOverride}" | from yaml)
          | upsert secret $secret
          | to yaml
        )

        if ("${mihomoConfigFile}" | path exists) and (open --raw "${mihomoConfigFile}") == $content {
          exit 0
        }

        let tmp_out = (mktemp --tmpdir-path "${mihomoStateDir}" "config.yaml.XXXXXX")
        try {
          $content | save --force $tmp_out
          ^${pkgs.coreutils}/bin/chmod 0600 $tmp_out
          mv --force $tmp_out "${mihomoConfigFile}"
        } catch { |err|
          rm --force $tmp_out
          error make { msg: $err.msg }
        }
      '';

      mihomoUpdate = pkgs.writers.writeNuBin "mihomo-sub-update" ''
        ^${pkgs.coreutils}/bin/install -d -m 0700 "${mihomoStateDir}"

        let sub_url = (open --raw "${config.sops.secrets.mihomo-subscribe.path}" | str trim)
        if ($sub_url | is-empty) {
          error make { msg: "mihomo-subscribe secret is empty" }
        }

        let tmp_fetch = (mktemp --tmpdir-path "${mihomoStateDir}" "fetched.yaml.XXXXXX")
        try {
          $"url = \"($sub_url)\"\n"
          | ^${pkgs.curl}/bin/curl -fsSL --retry 2 --connect-timeout 15 --max-time 60 -A "clash.meta" -K - -o $tmp_fetch

          let doc = (open --raw $tmp_fetch | from yaml)
          let has_proxies = ($doc | get -o proxies | default [] | is-not-empty)
          let has_providers = ($doc | get -o proxy-providers | default {} | is-not-empty)
          if not ($has_proxies or $has_providers) {
            error make { msg: "fetched subscription has no proxies or proxy-providers" }
          }

          ^${pkgs.coreutils}/bin/chmod 0600 $tmp_fetch
          let old_hash = if ("${mihomoConfigFile}" | path exists) {
            open --raw "${mihomoConfigFile}" | hash sha256
          } else {
            ""
          }

          mv --force $tmp_fetch "${mihomoFetchedFile}"
          ^${lib.getExe mihomoMerge}

          let new_hash = (open --raw "${mihomoConfigFile}" | hash sha256)
          let is_active = (^${pkgs.systemd}/bin/systemctl is-active --quiet mihomo.service | complete).exit_code == 0
          if ($old_hash != $new_hash) or (not $is_active) {
            ^${pkgs.systemd}/bin/systemctl restart mihomo.service
          }
        } catch { |err|
          rm --force $tmp_fetch
          error make { msg: $err.msg }
        }
      '';
    in
    {
      services.mihomo = {
        enable = true;
        tunMode = true;
        configFile = mihomoConfigFile;
        webui = pkgs.metacubexd;
      };

      systemd.services.mihomo-sub-merge = {
        description = "Merge Mihomo subscription with declarative overrides";
        wantedBy = [ "mihomo.service" ];
        before = [ "mihomo.service" ];
        restartTriggers = [ mihomoOverride ];
        unitConfig.ConditionPathExists = mihomoFetchedFile;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = lib.getExe mihomoMerge;
        };
      };

      systemd.services.mihomo = {
        after = [ "mihomo-sub-merge.service" ];
        wants = [ "mihomo-sub-merge.service" ];
        restartTriggers = [ mihomoOverride ];
        unitConfig.ConditionPathExists = mihomoConfigFile;
      };

      systemd.services.mihomo-resume = {
        description = "Restart Mihomo after system resume";
        wantedBy = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
        after = [
          "suspend.target"
          "hibernate.target"
          "hybrid-sleep.target"
          "suspend-then-hibernate.target"
        ];
        serviceConfig = {
          Type = "oneshot";
          ExecStartPre = "${pkgs.coreutils}/bin/sleep 2";
          ExecStart = "${pkgs.systemd}/bin/systemctl try-restart mihomo.service";
        };
      };

      systemd.services.mihomo-sub-update = {
        description = "Fetch and merge Mihomo subscription";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = {
          Type = "oneshot";
          StateDirectory = "mihomo-sub";
          StateDirectoryMode = "0700";
          ExecStart = "${pkgs.util-linux}/bin/flock ${mihomoStateDir}/.lock ${lib.getExe mihomoUpdate}";
        };
      };

      systemd.timers.mihomo-sub-update = {
        description = "Periodically update Mihomo subscription";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnBootSec = "2min";
          OnUnitActiveSec = "12h";
          Persistent = true;
        };
      };

      sops.secrets.mihomo-secret.restartUnits = [
        "mihomo-sub-merge.service"
        "mihomo.service"
      ];

      systemd.services.mihomo-sub-bootstrap = {
        description = "Initial fetch of Mihomo subscription";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        unitConfig = {
          ConditionPathExists = "!${mihomoFetchedFile}";
          StartLimitIntervalSec = 300;
          StartLimitBurst = 10;
        };
        serviceConfig = {
          Type = "exec";
          Restart = "on-failure";
          RestartSec = "15s";
          StateDirectory = "mihomo-sub";
          StateDirectoryMode = "0700";
          ExecStart = "${pkgs.util-linux}/bin/flock ${mihomoStateDir}/.lock ${lib.getExe mihomoUpdate}";
        };
      };

      # TUN 网卡由 mihomo 创建：放行 Meta 上的流量并跳过反向路径检查
      networking.firewall.trustedInterfaces = [ "Meta" ];
      networking.firewall.extraReversePathFilterRules = ''
        iifname { "Meta" } accept comment "allow reverse path for mihomo tun"
      '';

      preservation.preserveAt."/persist".directories = [
        {
          directory = "/var/lib/mihomo-sub";
          mode = "0700";
        }
        {
          directory = "/var/lib/private";
          mode = "0700";
        }
      ];
    };
}
