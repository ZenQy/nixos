{
  config,
  secrets,
  lib,
  ...
}:
with lib;

let
  cfg = config.zenith.podman;
in

{
  options.zenith.podman = {
    qd.enable = mkOption {
      type = types.bool;
      default = false;
      description = "是否启用qd";
    };
    qinglong.enable = mkOption {
      type = types.bool;
      default = false;
      description = "是否启用青龙";
    };
    traffmonetizer.enable = mkOption {
      type = types.bool;
      default = false;
      description = "是否启用traffmonetizer";
    };
  };

  config = mkMerge [
    (mkIf cfg.qd.enable {
      virtualisation.oci-containers.containers = {
        qd = {
          autoStart = true;
          pull = "newer";
          image = "docker.io/qdtoday/qd:lite-latest";
          ports = [ "8923:80" ];
          volumes = [ "qd:/usr/src/app/config" ];
        };
      };
    })
    (mkIf cfg.qinglong.enable {
      virtualisation.oci-containers.containers = {
        qinglong = {
          autoStart = true;
          pull = "newer";
          image = "docker.io/whyour/qinglong:latest";
          ports = [ "5700:5700" ];
          volumes = [ "qinglong:/ql/data" ];
        };
      };
    })
    (mkIf cfg.traffmonetizer.enable {
      virtualisation.oci-containers.containers = {
        traffmonetizer = {
          autoStart = true;
          pull = "newer";
          image = "docker.io/traffmonetizer/cli_v2:latest";
          cmd = [
            "start"
            "accept"
            "--token"
            secrets.traffmonetizer.token
            "--device-name"
            config.networking.hostName
          ];
        };
      };
    })
  ];
}
