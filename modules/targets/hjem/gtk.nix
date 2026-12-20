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
  useRumGtk = hasRumGtk && config.rum.misc.gtk.enable;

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
  gtkCssFile = pkgs.writeText "kroma-${cfg.name}-gtk.css" gtkCss;

  rawSettings = {
    theme-name = themeName;
    application-prefer-dark-theme = isDark;
  }
  // lib.optionalAttrs (fontName != null) { font-name = fontName; }
  // lib.optionalAttrs (iconTheme != null) { icon-theme-name = iconTheme; }
  // lib.optionalAttrs (cfg.cursor.name != null) {
    cursor-theme-name = cfg.cursor.name;
    cursor-theme-size = cfg.cursor.size;
  };

  settingsIniText =
    lib.concatStringsSep "\n" (
      [ "[Settings]" ]
      ++ lib.mapAttrsToList (
        k: v:
        let
          val = if builtins.isBool v then (if v then "true" else "false") else toString v;
        in
        "gtk-${k}=${val}"
      ) rawSettings
    )
    + "\n";
  settingsIniFile = pkgs.writeText "kroma-${cfg.name}-gtk-settings.ini" settingsIniText;

  extraPackages = lib.optional (t.themePackage != null) t.themePackage;
in
{
  options.kroma.targets.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable;
      description = "Theme GTK3 (adw-gtk3) and GTK4 (libadwaita) via `xdg.config.files` (or merges into `rum.misc.gtk` if you explicitly enabled it).";
    };

    themeName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Override GTK3 theme name (defaults to `adw-gtk3-dark` or `adw-gtk3`).";
    };

    themePackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = pkgs.adw-gtk3;
      description = "GTK3 theme package to install (automatically nulled when NixOS `kroma.targets.gtk` already installed it).";
    };

    extraCss = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra CSS appended to `gtk-3.0/gtk.css` and `gtk-4.0/gtk.css`.";
    };
  };

  config = lib.mkMerge [
    # Only merge into `rum.misc.gtk` when the user explicitly enabled it.
    # Auto-enabling `rum.misc.gtk` would export `GTK_THEME=adw-gtk3-dark`, which bypasses
    # libadwaita's built-in GTK4 stylesheet and breaks `@define-color accent_bg_color`.
    (lib.optionalAttrs hasRumGtk {
      rum.misc.gtk = lib.mkIf (cfg.enable && cfg.palette != null && t.enable && useRumGtk) {
        packages = extraPackages;
        settings = lib.mapAttrs (_: lib.mkDefault) rawSettings;
        css = {
          gtk3 = lib.mkDefault gtkCss;
          gtk4 = lib.mkDefault gtkCss;
        };
      };
    })

    (lib.mkIf (cfg.enable && cfg.palette != null && t.enable && !useRumGtk) {
      packages = extraPackages;
      # Copy instead of symlinking into /nix/store so Flatpak sandboxes with
      # `xdg-config/gtk-{3,4}.0:ro` can read these files without broken store symlinks.
      xdg.config.files = {
        "gtk-3.0/gtk.css" = {
          source = lib.mkDefault gtkCssFile;
          type = lib.mkDefault "copy";
          permissions = lib.mkDefault "0644";
        };
        "gtk-4.0/gtk.css" = {
          source = lib.mkDefault gtkCssFile;
          type = lib.mkDefault "copy";
          permissions = lib.mkDefault "0644";
        };
        "gtk-3.0/settings.ini" = {
          source = lib.mkDefault settingsIniFile;
          type = lib.mkDefault "copy";
          permissions = lib.mkDefault "0644";
        };
        "gtk-4.0/settings.ini" = {
          source = lib.mkDefault settingsIniFile;
          type = lib.mkDefault "copy";
          permissions = lib.mkDefault "0644";
        };
      };
    })
  ];
}
