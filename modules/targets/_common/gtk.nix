{
  mkOptions =
    {
      lib,
      pkgs,
      enableDefault,
      enableDescription,
    }:
    {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = enableDefault;
        description = enableDescription;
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

  mkCore =
    {
      kromaLib,
      lib,
      pkgs,
      cfg,
      t,
    }:
    let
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
        inherit (cfg) palette;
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
    in
    {
      inherit
        isDark
        themeName
        iconTheme
        fontName
        monoFontName
        gtkCss
        gtkCssFile
        rawSettings
        settingsIniFile
        ;
    };
}
