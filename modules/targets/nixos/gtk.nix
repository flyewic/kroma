{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.gtk;
in
{
  options.kroma.targets.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable;
      description = "Enable system-level GTK prerequisites (dconf + adw-gtk3 theme package).";
    };

    themePackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.adw-gtk3;
      description = "GTK3 theme package installed system-wide.";
    };
  };

  config = lib.mkIf (cfg.enable && t.enable) {
    programs.dconf.enable = lib.mkDefault true;
    environment.systemPackages = lib.optional (t.themePackage != null) t.themePackage;
  };
}
