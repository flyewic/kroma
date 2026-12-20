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

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  hasDconf = options ? dconf && options.dconf ? settings;
  hasHmGtk = options ? gtk && options.gtk ? enable;
  useHmGtk = hasHmGtk && config.gtk.enable;
  hasGtk3 = hasHmGtk && options.gtk ? gtk3;
  hasGtk4 = hasHmGtk && options.gtk ? gtk4;
  useHmGtk3 = useHmGtk && hasGtk3 && (!(options.gtk.gtk3 ? enable) || config.gtk.gtk3.enable);
  useHmGtk4 = useHmGtk && hasGtk4 && (!(options.gtk.gtk4 ? enable) || config.gtk.gtk4.enable);

  hasExplicitTheme =
    (options.gtk ? theme && config.gtk.theme != null)
    || (hasGtk3 && options.gtk.gtk3 ? theme && config.gtk.gtk3.theme != null);
  hasExplicitColorScheme = options.gtk ? colorScheme && config.gtk.colorScheme != null;
  hasExplicitFont = options.gtk ? font && config.gtk.font != null;
  hasExplicitIconTheme = options.gtk ? iconTheme && config.gtk.iconTheme != null;
  hasExplicitCursorTheme = options.gtk ? cursorTheme && config.gtk.cursorTheme != null;

  isDark = cfg.polarity == "dark";
  themeName =
    if t.themeName != null then
      t.themeName
    else if isDark then
      "adw-gtk3-dark"
    else
      "adw-gtk3";
  iconTheme = cfg.icons.active;
  fontName =
    if cfg.fonts.sansSerif.name != null then
      "${cfg.fonts.sansSerif.name} ${toString cfg.fonts.sizes.applications}"
    else
      null;
  monoFontName =
    if cfg.fonts.monospace.name != null then
      "${cfg.fonts.monospace.name} ${toString cfg.fonts.sizes.terminal}"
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

  hmExtraConfigBase =
    lib.optionalAttrs (!hasExplicitColorScheme) {
      gtk-application-prefer-dark-theme = isDark;
    }
    // lib.optionalAttrs (fontName != null && !hasExplicitFont) {
      gtk-font-name = fontName;
    }
    // lib.optionalAttrs (iconTheme != null && !hasExplicitIconTheme) {
      gtk-icon-theme-name = iconTheme;
    }
    // lib.optionalAttrs (cfg.cursor.name != null && !hasExplicitCursorTheme) {
      gtk-cursor-theme-name = cfg.cursor.name;
      gtk-cursor-theme-size = cfg.cursor.size;
    };

  hmGtk3ExtraConfig =
    hmExtraConfigBase
    // lib.optionalAttrs (!hasExplicitTheme) {
      gtk-theme-name = themeName;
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

  enabled = cfg.enable && cfg.palette != null && t.enable;
in
{
  options.kroma.targets.gtk = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && isLinux;
      description = "Theme GTK3 (adw-gtk3) and GTK4 (libadwaita) via `xdg.configFile` (or merges into Home Manager `gtk` when `gtk.enable = true`).";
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
    (lib.mkIf enabled {
      home.packages = lib.optional (t.themePackage != null) t.themePackage;
    })

    # When Home Manager `gtk.enable = true`, merge into `gtk.gtk3` / `gtk.gtk4` instead of
    # writing `xdg.configFile` directly (which collides with HM's generated `settings.ini` / `gtk.css`).
    # Avoid setting `gtk.gtk4.theme` so libadwaita's built-in stylesheet is preserved.
    (lib.optionalAttrs hasGtk3 {
      gtk.gtk3 = lib.mkIf (enabled && useHmGtk3) {
        extraConfig = lib.mapAttrs (_: lib.mkDefault) hmGtk3ExtraConfig;
        extraCss = lib.mkOrder 600 gtkCss;
      };
    })

    (lib.optionalAttrs hasGtk4 {
      gtk.gtk4 = lib.mkIf (enabled && useHmGtk4) {
        extraConfig = lib.mapAttrs (_: lib.mkDefault) hmExtraConfigBase;
        extraCss = lib.mkOrder 600 gtkCss;
      };
    })

    # Sync `org/gnome/desktop/interface` into dconf so libadwaita, portals, browsers,
    # and Flatpaks see `prefers-color-scheme: dark` on standalone Home Manager too.
    (lib.optionalAttrs hasDconf {
      dconf.settings."org/gnome/desktop/interface" = lib.mkIf enabled (
        {
          color-scheme = lib.mkDefault (if isDark then "prefer-dark" else "default");
          gtk-theme = lib.mkDefault themeName;
        }
        // lib.optionalAttrs (fontName != null) {
          font-name = lib.mkDefault fontName;
          document-font-name = lib.mkDefault fontName;
        }
        // lib.optionalAttrs (monoFontName != null) {
          monospace-font-name = lib.mkDefault monoFontName;
        }
        // lib.optionalAttrs (iconTheme != null) {
          icon-theme = lib.mkDefault iconTheme;
        }
        // lib.optionalAttrs (cfg.cursor.name != null) {
          cursor-theme = lib.mkDefault cfg.cursor.name;
          cursor-size = lib.mkDefault cfg.cursor.size;
        }
      );
    })

    # Use priority 1100 so user overrides via either `.source` (100) or `.text` (HM derives `.source` at 1000) win cleanly.
    (lib.mkIf (enabled && !useHmGtk3) {
      xdg.configFile = {
        "gtk-3.0/gtk.css".source = lib.mkOverride 1100 gtkCssFile;
        "gtk-3.0/settings.ini".source = lib.mkOverride 1100 settingsIniFile;
      };
    })

    (lib.mkIf (enabled && !useHmGtk4) {
      xdg.configFile = {
        "gtk-4.0/gtk.css".source = lib.mkOverride 1100 gtkCssFile;
        "gtk-4.0/settings.ini".source = lib.mkOverride 1100 settingsIniFile;
      };
    })
  ];
}
