{ pkgs, ... }:

{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
  };

  environment.etc."xdg/noctalia/settings.toml".source =
    let
      settings = {
        wallpaper = {
          # 指定存放壁纸的文件夹路径
          directory = "${pkgs.wallpapers}/share/image";
          # 填充模式：fill（铺满裁剪）| fit（完整适应）| stretch（拉伸）| center（居中）
          fill_mode = "fill";
          # 切换过渡动画配置（可写多个，每次随机选用）
          transition = [
            "fade"
            "wipe"
            "disc"
            "stripes"
            "zoom"
            "honeycomb"
            "vortex"
            "pixel"
            "diamond"
            "golden"
            "melt"
            "crt"
          ];
          transition_duration = 1500; # 动画时长（毫秒）
          transition_on_startup = true; # 启动时是否显示渐变动画
          automation = {
            # 开启自动壁纸轮播（开启后每次启动也会自动从目录随机选一张）
            enabled = true;
            # 切换时间间隔（单位：秒，例如 1800 代表每 30 分钟换一张）
            interval_seconds = 1800;
            # 轮播顺序："random"（随机）或 "alphabetical"（按字母顺序）
            order = "random";
            # 是否递归扫描子文件夹中的图片（默认 false）
            recursive = false;
            # 当有窗口处于全屏状态时是否暂停切换（避免打扰看视频或游戏）
            pause_on_fullscreen = true;
          };
        };
      };
    in
    (pkgs.formats.toml { }).generate "settings.toml" settings;
}
