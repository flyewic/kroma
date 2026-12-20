{ kromaLib }:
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
  hasRumGtk = options ? rum && options.rum ? misc && options.rum.misc ? gtk;

  isDark = cfg.polarity == "dark";
  themeName =
    if t.themeName != null then
      t.themeName
    else if isDark then
      "adw-gtk3-dark"
    else
      "adw-gtk3";
  iconTheme = if isDark then cfg.icons.dark else cfg.icons.light;
  fontName =
    if cfg.fonts.sansSerif.name != null then
      "${cfg.fonts.sansSerif.name} ${toString cfg.fonts.sizes.applications}"
    else
      null;

  gtkCss = kromaLib.targets.mkGtkCss {
    palette = cfg.palette;
    inherit (t) extraCss;
  };

  settingsAttrs = {
    theme-name = lib.mkDefault themeName;
    application-prefer-dark-theme = lib.mkDefault isDark;
  }
  // lib.optionalAttrs (fontName != null) {
    font-name = lib.mkDefault fontName;
  }
  // lib.optionalAttrs (iconTheme != null) {
    icon-theme-name = lib.mkDefault iconTheme;
  }
  // lib.optionalAttrs (cfg.cursor.name != null) {
    cursor-theme-name = lib.mkDefault cfg.cursor.name;
    cursor-theme-size = lib.mkDefault cfg.cursor.size;
  };

  iniLines =
    lib.concatStringsSep "\n" (
      [ "[Settings]" ]
      ++
        lib.mapAttrsToList
          (
            k: v:
            let
              val = if builtins.isBool v then (if v then "true" else "false") else toString v;
            in
            "gtk-${k}=${val}"
          )
          (
            {
              theme-name = themeName;
              application-prefer-dark-theme = isDark;
            }
            // lib.optionalAttrs (fontName != null) { font-name = fontName; }
            // lib.optionalAttrs (iconTheme != null) { icon-theme-name = iconTheme; }
            // lib.optionalAttrs (cfg.cursor.name != null) {
              cursor-theme-name = cfg.cursor.name;
              cursor-theme-size = cfg.cursor.size;
            }
          )
    )
    + "\n";

  extraPackages = lib.filter (p: p != null) [
    t.themePackage
    cfg.icons.package
    cfg.cursor.package
  ];
in
{
  options.kroma.targets.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable;
      description = "Theme GTK3 (adw-gtk3) and GTK4 (libadwaita) via `rum.misc.gtk` or `xdg.config.files`.";
    };

    themeName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Override GTK3 theme name (defaults to `adw-gtk3-dark` or `adw-gtk3`).";
    };

    themePackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.adw-gtk3;
      description = "GTK3 theme package to install.";
    };

    extraCss = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra CSS appended to `gtk-3.0/gtk.css` and `gtk-4.0/gtk.css`.";
    };
  };

  config =
    if hasRumGtk then
      lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
        rum.misc.gtk = {
          enable = lib.mkDefault true;
          packages = extraPackages;
          settings = settingsAttrs;
          css = {
            gtk3 = lib.mkDefault gtkCss;
            gtk4 = lib.mkDefault gtkCss;
          };
        };
      }
    else
      lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
        packages = extraPackages;
        xdg.config.files = {
          "gtk-3.0/gtk.css".text = lib.mkDefault gtkCss;
          "gtk-4.0/gtk.css".text = lib.mkDefault gtkCss;
          "gtk-3.0/settings.ini".text = lib.mkDefault iniLines;
          "gtk-4.0/settings.ini".text = lib.mkDefault iniLines;
        };
      };
}
