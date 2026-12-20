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

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  hasHmQt = options ? qt && options.qt ? enable;
  hasQt5ctSettings = hasHmQt && options.qt ? qt5ctSettings;
  hasQt6ctSettings = hasHmQt && options.qt ? qt6ctSettings;
  hmPlatformTheme =
    if hasHmQt && options.qt ? platformTheme && options.qt.platformTheme ? name then
      config.qt.platformTheme.name
    else
      null;
  usesQtctPlatform = hmPlatformTheme == null || hmPlatformTheme == "qtct";
  hmStyleName =
    if hasHmQt && options.qt ? style && options.qt.style ? name && config.qt.style.name != null then
      config.qt.style.name
    else
      t.style;
  qt5ctManaged = hasQt5ctSettings && config.qt.enable && usesQtctPlatform;
  qt6ctManaged = hasQt6ctSettings && config.qt.enable && usesQtctPlatform;

  iconTheme = cfg.icons.active;

  colorsText = kromaLib.targets.mkQtctColors cfg.palette;
  colorsFile = pkgs.writeText "kroma-${cfg.name}-qtct.conf" colorsText;

  fontLine = name: size: ''"${name},${toString size},-1,5,50,0,0,0,0,0"'';

  generalFont = cfg.fonts.sansSerif.name;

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
      style = lib.mkDefault hmStyleName;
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
      default = cfg.autoEnable && isLinux;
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
