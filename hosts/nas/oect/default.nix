{
  config,
  secrets,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware.nix
  ];

  systemd.network.networks.eth0 = {
    name = "eth0";
    networkConfig =
      let
        host = config.networking.hostName;
      in
      {
        DHCP = "ipv6";
      }
      // secrets.hosts."${host}".network;
  };

  zenith = {
    aria2.enable = true;
    freellmapi.enable = true;
    openlist.enable = true;
    transmission.enable = true;
  };

  services.caddy = {
    enable = true;
    extraConfig = ''

      :443 {
        tls internal
        reverse_proxy :5244
      }

      :6868 {
        root * ${pkgs.ariang}/share/ariang
        file_server browse
      }

      :8080 {
        root * /storage
        file_server browse
      }

    '';
  };
}
