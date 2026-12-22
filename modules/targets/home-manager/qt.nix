{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonQt = import ../_common/qt.nix;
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

  core = commonQt.mkCore {
    inherit
      kromaLib
      lib
      pkgs
      cfg
      t
      ;
    style = hmStyleName;
  };

  qtctSettingsAttr = {
    Appearance = {
      color_scheme_path = lib.mkDefault "${core.colorsFile}";
      custom_palette = lib.mkDefault true;
      standard_dialogs = lib.mkDefault t.standardDialogs;
      style = lib.mkDefault hmStyleName;
    }
    // lib.optionalAttrs (core.iconTheme != null) {
      icon_theme = lib.mkDefault core.iconTheme;
    };
  }
  // lib.optionalAttrs (cfg.fonts.monospace.name != null || core.generalFont != null) {
    Fonts =
      lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        fixed = lib.mkDefault (core.fontLine cfg.fonts.monospace.name cfg.fonts.sizes.applications);
      }
      // lib.optionalAttrs (core.generalFont != null) {
        general = lib.mkDefault (core.fontLine core.generalFont cfg.fonts.sizes.applications);
      };
  };

  enabled = cfg.enable && cfg.palette != null && t.enable;
in
{
  options.kroma.targets.qt = commonQt.mkOptions {
    inherit lib;
    enableDefault = cfg.autoEnable && isLinux;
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
        "qt5ct/colors/${cfg.name}.conf".source = lib.mkOverride 1100 core.colorsFile;
        "qt6ct/colors/${cfg.name}.conf".source = lib.mkOverride 1100 core.colorsFile;
      }
      // lib.optionalAttrs (!qt5ctManaged) {
        "qt5ct/qt5ct.conf".source = lib.mkOverride 1100 core.qtctConfFile;
      }
      // lib.optionalAttrs (!qt6ctManaged) {
        "qt6ct/qt6ct.conf".source = lib.mkOverride 1100 core.qtctConfFile;
      };
    })
  ];
}
