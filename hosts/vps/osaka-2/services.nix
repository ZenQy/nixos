{
  pkgs,
  secrets,
  ...
}:

{

  zenith = {
    Ech0.enable = true;
    cachix.enable = true;
    monitor.enable = true;
    openlist.enable = true;
    rclone = {
      enable = true;
      path = [
        {
          source = "/var/lib/monitor";
          dest = "/osaka-arm/monitor";
        }
      ];
    };
  };
  services = {
    caddy = {
      enable = true;
      extraConfig = ''

        f.${secrets.domain} ${secrets.domain} {
          root * /var/lib/caddy/file
          file_server browse
        }

        e.${secrets.domain} {
        	reverse_proxy :6277
        }

        ${secrets.monitor.site} {
        	reverse_proxy :${secrets.monitor.port}
        }

        t.${secrets.domain} {
          root * ${pkgs.it-tools}/lib
          file_server browse
        }

        d.${secrets.domain} {
        	reverse_proxy :3000
        }

        card.${secrets.domain} {
        	reverse_proxy :3000
        }

      '';
    };

    # vaultwarden = {
    #   enable = true;
    #   config = {
    #     DOMAIN = "https://p.${secrets.domain}";
    #     SIGNUPS_ALLOWED = true;
    #     WEB_VAULT_FOLDER = "${config.services.vaultwarden.webVaultPackage}/share/vaultwarden/vault";
    #     WEB_VAULT_ENABLED = true;
    #     ROCKET_ADDRESS = "127.0.0.1";
    #     ROCKET_PORT = 8222;
    #   };
    # };
  };

  systemd.services.credit-remind = {
    description = "信用卡还款提醒";
    after = [ "network.target" ];
    wantedBy = [ "multi-user.target" ];
    environment = {
      STATIC_DIR = "${pkgs.credit-remind}/share";
    };
    serviceConfig = {
      StateDirectory = "credit-remind";
      WorkingDirectory = "/var/lib/credit-remind";
      ExecStart = ''
        ${pkgs.credit-remind}/bin/credit-remind
      '';
      RestartSec = 5;
      Restart = "on-failure";
    };
  };

  # environment.systemPackages = with pkgs; [
  #   wgcf
  # ];
}
