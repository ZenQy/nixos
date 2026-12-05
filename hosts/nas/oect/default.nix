{
  config,
  lib,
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

  systemd.services.mediamtx.serviceConfig = {
    User = lib.mkForce "nixos";
    Group = lib.mkForce "wheel";
    ReadWritePaths = [ "/storage/camera_records" ];
  };
  services.mediamtx = {
    enable = true;
    settings = {
      # 开启 WebRTC 服务（方便直接用电脑/手机浏览器低延迟看实时画面）
      webrtc = "yes";
      webrtcAddress = ":8889";

      # 开启 RTSP 服务
      rtsp = "yes";
      rtspAddress = ":8554";

      # 路径配置（核心录制逻辑）
      paths =
        let
          phone_cam = {

            # 强制使用 TCP 拉流，防止 Wi-Fi 波动导致花屏
            rtspTransport = "tcp";
            # 即使没有人在看网页，也保持后台持续拉流（24小时录制必须开启）
            sourceOnDemand = "no";

            # === 24小时自动录制配置 ===
            record = "yes";
            # 录像保存路径格式（支持按日期建文件夹，%path 会自动替换为 OnePlus_5T）
            recordPath = "/storage/camera_records/%path/%Y-%m-%d_%H-%M-%S";
            # 录制格式（fmp4 抗断电能力最强，意外断电不会损坏整个视频文件）
            recordFormat = "fmp4";
            # 每个视频切片的时长（1h 代表每小时保存一个文件）
            recordPartDuration = "1s";
            recordSegmentDuration = "1h";
            # 自动删除超过指定时间的旧录像（例如 168h = 7天，0s 为永久保留）
            recordDeleteAfter = "168h";
          };
        in
        {
          # 自定义摄像头名称，例如 phone_cam
          OnePlus_5T = phone_cam // {
            # 填入安卓手机推流 App 的 RTSP 地址
            source = "rtsp://10.0.0.203:8554/live";
          };

        };

    };
  };
}
