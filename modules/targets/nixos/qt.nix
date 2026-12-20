{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.qt;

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
  isPlasma6 =
    options ? services
    && options.services ? desktopManager
    && options.services.desktopManager ? plasma6
    && config.services.desktopManager.plasma6.enable;
  isGnome =
    (
      options ? services
      && options.services ? desktopManager
      && options.services.desktopManager ? gnome
      && config.services.desktopManager.gnome.enable
    )
    || (
      options ? services
      && options.services ? xserver
      && options.services.xserver ? desktopManager
      && options.services.xserver.desktopManager ? gnome
      && config.services.xserver.desktopManager.gnome.enable
    );
  isLxqt =
    options ? services
    && options.services ? xserver
    && options.services.xserver ? desktopManager
    && options.services.xserver.desktopManager ? lxqt
    && config.services.xserver.desktopManager.lxqt.enable;

  defaultPlatformTheme =
    if isPlasma6 && !(isGnome || isLxqt) then
      "kde"
    else if isGnome && !(isPlasma6 || isLxqt) then
      "gnome"
    else if isLxqt && !(isPlasma6 || isGnome) then
      "lxqt"
    else
      "qt5ct";
in
{
  options.kroma.targets.qt = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && isGraphical;
      description = "Configure NixOS Qt platform theme (`qt5ct` on standalone WMs, or DE-native `kde`/`gnome`/`lxqt`) on graphical hosts.";
    };

    platformTheme = lib.mkOption {
      type = lib.types.str;
      default = defaultPlatformTheme;
      description = "Value passed to `qt.platformTheme`.";
    };
  };

  config = lib.mkIf (cfg.enable && t.enable) {
    qt = {
      enable = lib.mkDefault true;
      platformTheme = lib.mkDefault t.platformTheme;
    };
  };
}
