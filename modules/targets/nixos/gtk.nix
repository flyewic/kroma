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
  hasDconfProfiles =
    options ? programs && options.programs ? dconf && options.programs.dconf ? profiles;
  isDark = cfg.polarity == "dark";
  themeName = if isDark then "adw-gtk3-dark" else "adw-gtk3";
  iconTheme = cfg.icons.active;
  sansFont =
    if cfg.fonts.sansSerif.name != null then
      "${cfg.fonts.sansSerif.name} ${toString cfg.fonts.sizes.applications}"
    else
      null;
  monoFont =
    if cfg.fonts.monospace.name != null then
      "${cfg.fonts.monospace.name} ${toString cfg.fonts.sizes.terminal}"
    else
      null;

  dconfInterfaceSettings = {
    color-scheme = if isDark then "prefer-dark" else "default";
    gtk-theme = themeName;
  }
  // lib.optionalAttrs (sansFont != null) {
    font-name = sansFont;
    document-font-name = sansFont;
  }
  // lib.optionalAttrs (monoFont != null) {
    monospace-font-name = monoFont;
  }
  // lib.optionalAttrs (iconTheme != null) {
    icon-theme = iconTheme;
  }
  // lib.optionalAttrs (cfg.cursor.name != null) {
    cursor-theme = cfg.cursor.name;
    cursor-size = lib.gvariant.mkInt32 cfg.cursor.size;
  };
in
{
  options.kroma.targets.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && isGraphical;
      description = "Enable system-level GTK prerequisites (dconf + color-scheme/interface defaults + adw-gtk3) on graphical hosts.";
    };

    themePackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.adw-gtk3;
      description = "GTK3 theme package installed system-wide.";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.enable && t.enable) {
      programs.dconf.enable = lib.mkDefault true;
      environment.systemPackages = lib.optional (t.themePackage != null) t.themePackage;
    })

    # Write `org/gnome/desktop/interface` defaults into dconf so libadwaita, xdg-desktop-portal-gtk,
    # browsers, Electron apps, and Flatpaks pick up `prefers-color-scheme: dark` cleanly.
    (lib.optionalAttrs hasDconfProfiles {
      programs.dconf.profiles.user.databases = lib.mkIf (cfg.enable && t.enable) [
        {
          lockAll = false;
          settings."org/gnome/desktop/interface" = dconfInterfaceSettings;
        }
      ];
    })
  ];
}
