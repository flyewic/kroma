{
  mkOptions =
    {
      lib,
      enableDefault,
    }:
    {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = enableDefault;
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

  mkCore =
    {
      kromaLib,
      lib,
      pkgs,
      cfg,
      t,
      style ? t.style,
    }:
    let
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
            "style=${style}"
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
      inherit
        iconTheme
        colorsFile
        fontLine
        generalFont
        qtctConfFile
        ;
    };
}
