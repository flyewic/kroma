{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.qt;
in
{
  options.kroma.targets.qt = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable;
      description = "Configure NixOS Qt platform theme (`qt5ct`/`qt6ct`) so Hjem Qt palettes apply.";
    };

    platformTheme = lib.mkOption {
      type = lib.types.str;
      default = "qt5ct";
      description = "Value passed to `qt.platformTheme`.";
    };
  };

  config = lib.mkIf (cfg.enable && t.enable) {
    qt = {
      enable = lib.mkDefault true;
      platformTheme = lib.mkDefault t.platformTheme;
    };

    environment.systemPackages = lib.optionals (t.platformTheme == "qt5ct") [
      pkgs.libsForQt5.qt5ct
      pkgs.qt6Packages.qt6ct
    ];
  };
}
