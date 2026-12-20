{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.qt;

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

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    xdg.config.files = {
      "qt5ct/qt5ct.conf".source = lib.mkDefault qtctConfFile;
      "qt6ct/qt6ct.conf".source = lib.mkDefault qtctConfFile;
      "qt5ct/colors/${cfg.name}.conf".source = lib.mkDefault colorsFile;
      "qt6ct/colors/${cfg.name}.conf".source = lib.mkDefault colorsFile;
    };
  };
}
