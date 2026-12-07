{
  config,
  lib,
  secrets,
  ...
}:

let
  inherit (builtins) elem;
  host = config.networking.hostName;
  useTuic = elem host sb.tuic.nodes;
  useHysteria2 = elem host sb.hysteria2.nodes;
  useVless = elem host sb.vless.nodes;
  sb = secrets.sing-box;
  tls = {
    enabled = true;
    alpn = "h3";
    certificate_provider = {
      type = "acme";
      domain = "${host}.${secrets.domain}";
      inherit (sb) dns01_challenge;
    };
  };

  tuicNode = {
    tag = "tuic";
    type = "tuic";
    listen = "::";
    listen_port = 443;
    users = [ { inherit (sb.tuic) uuid; } ];
    congestion_control = "bbr";
    zero_rtt_handshake = false;
    inherit tls;
  };
  hysteria2Node = {
    tag = "hysteria2";
    type = "hysteria2";
    listen = "::";
    listen_port = 443;
    users = [ { inherit (sb.hysteria2) password; } ];
    masquerade = {
      type = "proxy";
      url = "https://f.${secrets.domain}";
    };
    inherit tls;
  };
  vlessNode = {
    tag = "vless";
    type = "vless";
    listen = "::";
    listen_port = 80;
    users = [ { inherit (sb.vless) uuid; } ];
    multiplex.enabled = true;
    transport = {
      type = "ws";
      path = "/";
      headers.Host = sb.vless.host.cdn;
      max_early_data = 2048;
      early_data_header_name = "Sec-WebSocket-Protocol";
    };
    tls.enabled = false;
  };

  log = {
    level = "info";
    timestamp = true;
  };
  inbounds =
    lib.optional useTuic tuicNode
    ++ lib.optional useHysteria2 hysteria2Node
    ++ lib.optional useVless vlessNode;
  outbounds = [ { type = "direct"; } ];
in
{
  services.sing-box = {
    enable = useTuic || useHysteria2 || useVless;
    settings = {
      inherit log inbounds outbounds;
    };
  };

  networking.nftables = {
    enable = useHysteria2;
    checkRuleset = false;
    tables.hysteria = {
      family = "inet";
      content = ''
        chain prerouting {
          type nat hook prerouting priority dstnat; policy accept;
          iifname eth0 udp dport ${toString sb.hysteria2.portStart}-${toString sb.hysteria2.portEnd} counter redirect to :443
        }
      '';
    };
  };

}
