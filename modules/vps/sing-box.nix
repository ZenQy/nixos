{
  config,
  lib,
  secrets,
  ...
}:

let
  host = config.networking.hostName;
  useVless = host == "osaka-1";
  useTuic = host == "wawo";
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
    users = [ { inherit (sb.cloudflare) uuid; } ];
    multiplex.enabled = true;
    transport = {
      type = "ws";
      path = "/";
      headers.Host = sb.cloudflare.host;
    };
    tls.enabled = false;
  };
  log = {
    level = "info";
    timestamp = true;
  };
  inbounds =
    (
      if useTuic then
        [
          tuicNode
        ]
      else
        [ hysteria2Node ]
    )
    ++ (
      if useVless then
        [
          vlessNode
        ]
      else
        [ ]
    );
  outbounds = [ { type = "direct"; } ];
in
{
  services.sing-box = {
    enable = lib.mkDefault true;
    settings = {
      inherit log inbounds outbounds;
    };
  };
}
