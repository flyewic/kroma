{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.gtk;

  isGraphical =
    (options ? xdg && options.xdg ? portal && config.xdg.portal.enable)
    || (options ? services && options.services ? xserver && config.services.xserver.enable)
    || (
      options ? services
      && options.services ? displayManager
      && options.services.displayManager ? enable
      && config.services.displayManager.enable
    )
    || (
      options ? services
      && options.services ? displayManager
      && options.services.displayManager ? noctalia-greeter
      && config.services.displayManager.noctalia-greeter.enable
    )
    || (options ? services && options.services ? greetd && config.services.greetd.enable);
in
{
  options.kroma.targets.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && isGraphical;
      description = "Enable system-level GTK prerequisites (dconf + adw-gtk3 theme package) on graphical hosts.";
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
