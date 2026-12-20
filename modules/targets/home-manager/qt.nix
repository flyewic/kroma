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
  t = cfg.targets.qt;

  hasHmQt = options ? qt && options.qt ? enable;
  hasQt5ctSettings = hasHmQt && options.qt ? qt5ctSettings;
  hasQt6ctSettings = hasHmQt && options.qt ? qt6ctSettings;
  qt5ctManaged = hasQt5ctSettings && config.qt.enable;
  qt6ctManaged = hasQt6ctSettings && config.qt.enable;

  isDark = cfg.polarity == "dark";
  iconTheme = if isDark then cfg.icons.dark else cfg.icons.light;

  colorsText = kromaLib.targets.mkQtctColors cfg.palette;
  colorsFile = pkgs.writeText "kroma-${cfg.name}-qtct.conf" colorsText;

  fontLine = name: size: ''"${name},${toString size},-1,5,50,0,0,0,0,0"'';

  generalFont =
    if cfg.fonts.sansSerif.name != null then cfg.fonts.sansSerif.name else cfg.fonts.monospace.name;

  qtctConf =
    let
      appearanceLines = [
        "[Appearance]"
        "color_scheme_path=${colorsFile}"
        "custom_palette=true"
        "standard_dialogs=${t.standardDialogs}"
        "style=${t.style}"
      ]
      ++ lib.optional (iconTheme != null) "icon_theme=${iconTheme}";

      fontLines =
        lib.optional (
          cfg.fonts.monospace.name != null
        ) "fixed=${fontLine cfg.fonts.monospace.name cfg.fonts.sizes.applications}"
        ++ lib.optional (
          generalFont != null
        ) "general=${fontLine generalFont cfg.fonts.sizes.applications}";
    in
    lib.concatStringsSep "\n" (
      appearanceLines
      ++ lib.optionals (fontLines != [ ]) (
        [
          ""
          "[Fonts]"
        ]
        ++ fontLines
      )
    )
    + "\n";

  qtctConfFile = pkgs.writeText "kroma-${cfg.name}-qtct-settings.conf" qtctConf;

  qtctSettingsAttr = {
    Appearance = {
      color_scheme_path = lib.mkDefault "${colorsFile}";
      custom_palette = lib.mkDefault true;
      standard_dialogs = lib.mkDefault t.standardDialogs;
      style = lib.mkDefault t.style;
    }
    // lib.optionalAttrs (iconTheme != null) {
      icon_theme = lib.mkDefault iconTheme;
    };
  }
  // lib.optionalAttrs (cfg.fonts.monospace.name != null || generalFont != null) {
    Fonts =
      lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        fixed = lib.mkDefault (fontLine cfg.fonts.monospace.name cfg.fonts.sizes.applications);
      }
      // lib.optionalAttrs (generalFont != null) {
        general = lib.mkDefault (fontLine generalFont cfg.fonts.sizes.applications);
      };
  };

  enabled = cfg.enable && cfg.palette != null && t.enable;
in
{
  options.kroma.targets.qt = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable;
      description = "Generate `qt5ct` and `qt6ct` configs and custom 21-role QPalette color schemes.";
    };

    style = lib.mkOption {
      type = lib.types.str;
      default = "Fusion";
      description = "Qt widget style set in `qt5ct.conf` and `qt6ct.conf`.";
    };

    standardDialogs = lib.mkOption {
      type = lib.types.enum [
        "default"
        "gtk2"
        "gtk3"
        "kde"
        "xdgdesktopportal"
      ];
      default = "xdgdesktopportal";
      description = "Qt standard dialog integration.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasQt5ctSettings {
      qt.qt5ctSettings = lib.mkIf (enabled && qt5ctManaged) qtctSettingsAttr;
    })

    (lib.optionalAttrs hasQt6ctSettings {
      qt.qt6ctSettings = lib.mkIf (enabled && qt6ctManaged) qtctSettingsAttr;
    })

    (lib.mkIf enabled {
      xdg.configFile = {
        "qt5ct/colors/${cfg.name}.conf".source = lib.mkOverride 1100 colorsFile;
        "qt6ct/colors/${cfg.name}.conf".source = lib.mkOverride 1100 colorsFile;
      }
      // lib.optionalAttrs (!qt5ctManaged) {
        "qt5ct/qt5ct.conf".source = lib.mkOverride 1100 qtctConfFile;
      }
      // lib.optionalAttrs (!qt6ctManaged) {
        "qt6ct/qt6ct.conf".source = lib.mkOverride 1100 qtctConfFile;
      };
    })
  ];
}
