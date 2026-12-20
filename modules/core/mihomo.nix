_:

{
  flake.modules.nixos.mihomo =
    { config, pkgs, ... }:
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

      mihomoMerge = pkgs.writeShellApplication {
        name = "mihomo-sub-merge";
        runtimeInputs = with pkgs; [
          coreutils
          yq-go
        ];

        text = ''
          install -d -m 0700 "${mihomoStateDir}"
          [ -s "${mihomoFetchedFile}" ]

          tmp_out="$(mktemp "${mihomoStateDir}/config.yaml.XXXXXX")"
          trap 'rm -f "$tmp_out"' EXIT

          # 保留机场订阅的 proxies / proxy-groups / rules，只覆写局部策略与冲突端口
          yq '
            del(
              .port,
              .["socks-port"],
              .["redir-port"],
              .["tproxy-port"],
              .secret,
              .["external-ui"],
              .dns,
              .sniffer,
              .tun,
              .profile,
              .["geox-url"]
            ) |
            . * load("${mihomoOverride}")
          ' "${mihomoFetchedFile}" > "$tmp_out"

          chmod 0600 "$tmp_out"
          if [ ! -f "${mihomoConfigFile}" ] || ! cmp -s "$tmp_out" "${mihomoConfigFile}"; then
            mv "$tmp_out" "${mihomoConfigFile}"
          fi
        '';
      };

      mihomoUpdate = pkgs.writeShellApplication {
        name = "mihomo-sub-update";
        runtimeInputs = with pkgs; [
          coreutils
          curl
          systemd
          util-linux
          yq-go
        ];
        text = ''
          install -d -m 0700 "${mihomoStateDir}"
          exec 9>"${mihomoStateDir}/.lock"
          flock -x 9

          sub_url="$(tr -d '\r\n' < "${config.sops.secrets.mihomo-subscribe.path}")"
          if [ -z "$sub_url" ]; then
            echo "mihomo-subscribe secret is empty" >&2
            exit 1
          fi

          tmp_fetch="$(mktemp "${mihomoStateDir}/fetched.yaml.XXXXXX")"
          trap 'rm -f "$tmp_fetch"' EXIT

          # 通过 stdin 传给 curl，避免订阅链接出现在进程参数中
          printf 'url = "%s"\n' "$sub_url" | curl -fsSL \
            --retry 2 \
            --connect-timeout 15 \
            --max-time 60 \
            -A "clash.meta" \
            -K - \
            -o "$tmp_fetch"

          yq -e '(.proxies | length > 0) or (.["proxy-providers"] | length > 0)' "$tmp_fetch" >/dev/null

          chmod 0600 "$tmp_fetch"
          old_hash=""
          if [ -f "${mihomoConfigFile}" ]; then
            old_hash="$(sha256sum "${mihomoConfigFile}" | cut -d' ' -f1)"
          fi

          mv "$tmp_fetch" "${mihomoFetchedFile}"
          ${mihomoMerge}/bin/mihomo-sub-merge

          new_hash="$(sha256sum "${mihomoConfigFile}" | cut -d' ' -f1)"
          if [ "$old_hash" != "$new_hash" ] || ! systemctl is-active --quiet mihomo.service; then
            systemctl restart mihomo.service
          fi
        '';
      };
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
          ExecStart = "${mihomoMerge}/bin/mihomo-sub-merge";
        };
      };

      systemd.services.mihomo = {
        after = [ "mihomo-sub-merge.service" ];
        wants = [ "mihomo-sub-merge.service" ];
        restartTriggers = [ mihomoOverride ];
        unitConfig.ConditionPathExists = mihomoConfigFile;
      };

      systemd.services.mihomo-sub-update = {
        description = "Fetch and merge Mihomo subscription";
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${mihomoUpdate}/bin/mihomo-sub-update";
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

      systemd.services.mihomo-sub-bootstrap = {
        description = "Initial fetch of Mihomo subscription";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        unitConfig.ConditionPathExists = "!${mihomoFetchedFile}";
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${mihomoUpdate}/bin/mihomo-sub-update";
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
