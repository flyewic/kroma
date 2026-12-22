{
  mkOptions =
    {
      lib,
      enableDefault,
      enableDescription,
      manageDescription,
    }:
    {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = enableDefault;
        description = enableDescription;
      };

      manageKdeglobals = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = manageDescription;
      };
    };

  mkCore =
    {
      kromaLib,
      lib,
      pkgs,
      cfg,
    }:
    let
      schemeText = kromaLib.targets.mkKdeColorScheme {
        inherit (cfg) palette;
        inherit (cfg) name;
      };
      schemeFile = pkgs.writeText "kroma-${cfg.name}.colors" schemeText;

      kdeFont = name: size: "${name},${toString size},-1,5,400,0,0,0,0,0,0,0,0,0,0,1";
      extraSections = lib.concatStringsSep "\n" (
        lib.optional (cfg.icons.active != null) ''
          [Icons]
          Theme=${cfg.icons.active}
        ''
        ++ lib.optional (cfg.fonts.sansSerif.name != null || cfg.fonts.monospace.name != null) (
          lib.concatStringsSep "\n" (
            [ "[General]" ]
            ++ lib.optional (
              cfg.fonts.sansSerif.name != null
            ) "font=${kdeFont cfg.fonts.sansSerif.name cfg.fonts.sizes.applications}"
            ++ lib.optional (
              cfg.fonts.monospace.name != null
            ) "fixed=${kdeFont cfg.fonts.monospace.name cfg.fonts.sizes.terminal}"
          )
          + "\n"
        )
      );
      kdeglobalsFile =
        if extraSections == "" then
          schemeFile
        else
          pkgs.writeText "kroma-${cfg.name}-kdeglobals" "${schemeText}\n${extraSections}";
    in
    {
      inherit schemeFile kdeglobalsFile;
    };
}
