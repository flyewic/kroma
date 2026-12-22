{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonGtk = import ../_common/gtk.nix;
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
    (hasHmGtk && options.gtk ? theme && config.gtk.theme != null)
    || (hasGtk3 && options.gtk.gtk3 ? theme && config.gtk.gtk3.theme != null);
  hasExplicitColorScheme = hasHmGtk && options.gtk ? colorScheme && config.gtk.colorScheme != null;
  hasExplicitFont = hasHmGtk && options.gtk ? font && config.gtk.font != null;
  hasExplicitIconTheme = hasHmGtk && options.gtk ? iconTheme && config.gtk.iconTheme != null;
  hasExplicitCursorTheme = hasHmGtk && options.gtk ? cursorTheme && config.gtk.cursorTheme != null;

  core = commonGtk.mkCore {
    inherit
      kromaLib
      lib
      pkgs
      cfg
      t
      ;
  };

  hmExtraConfigBase =
    lib.optionalAttrs (!hasExplicitColorScheme) {
      gtk-application-prefer-dark-theme = core.isDark;
    }
    // lib.optionalAttrs (core.fontName != null && !hasExplicitFont) {
      gtk-font-name = core.fontName;
    }
    // lib.optionalAttrs (core.iconTheme != null && !hasExplicitIconTheme) {
      gtk-icon-theme-name = core.iconTheme;
    }
    // lib.optionalAttrs (cfg.cursor.name != null && !hasExplicitCursorTheme) {
      gtk-cursor-theme-name = cfg.cursor.name;
      gtk-cursor-theme-size = cfg.cursor.size;
    };

  hmGtk3ExtraConfig =
    hmExtraConfigBase
    // lib.optionalAttrs (!hasExplicitTheme) {
      gtk-theme-name = core.themeName;
    };

  enabled = cfg.enable && cfg.palette != null && t.enable;
in
{
  options.kroma.targets.gtk = commonGtk.mkOptions {
    inherit lib pkgs;
    enableDefault = cfg.autoEnable && isLinux;
    enableDescription = "Theme GTK3 (adw-gtk3) and GTK4 (libadwaita) via `xdg.configFile` (or merges into Home Manager `gtk` when `gtk.enable = true`).";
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
        extraCss = lib.mkOrder 600 core.gtkCss;
      };
    })

    (lib.optionalAttrs hasGtk4 {
      gtk.gtk4 = lib.mkIf (enabled && useHmGtk4) {
        extraConfig = lib.mapAttrs (_: lib.mkDefault) hmExtraConfigBase;
        extraCss = lib.mkOrder 600 core.gtkCss;
      };
    })

    # Sync `org/gnome/desktop/interface` into dconf so libadwaita, portals, browsers,
    # and Flatpaks see `prefers-color-scheme: dark` on standalone Home Manager too.
    (lib.optionalAttrs hasDconf {
      dconf.settings."org/gnome/desktop/interface" = lib.mkIf enabled (
        {
          color-scheme = lib.mkDefault (if core.isDark then "prefer-dark" else "default");
          gtk-theme = lib.mkDefault core.themeName;
        }
        // lib.optionalAttrs (core.fontName != null) {
          font-name = lib.mkDefault core.fontName;
          document-font-name = lib.mkDefault core.fontName;
        }
        // lib.optionalAttrs (core.monoFontName != null) {
          monospace-font-name = lib.mkDefault core.monoFontName;
        }
        // lib.optionalAttrs (core.iconTheme != null) {
          icon-theme = lib.mkDefault core.iconTheme;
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
        "gtk-3.0/gtk.css".source = lib.mkOverride 1100 core.gtkCssFile;
        "gtk-3.0/settings.ini".source = lib.mkOverride 1100 core.settingsIniFile;
      };
    })

    (lib.mkIf (enabled && !useHmGtk4) {
      xdg.configFile = {
        "gtk-4.0/gtk.css".source = lib.mkOverride 1100 core.gtkCssFile;
        "gtk-4.0/settings.ini".source = lib.mkOverride 1100 core.settingsIniFile;
      };
    })
  ];
}
