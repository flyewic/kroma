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
  t = cfg.targets.kde;
  hasXdgData = options ? xdg && options.xdg ? data && options.xdg.data ? files;

  schemeText = kromaLib.targets.mkKdeColorScheme {
    palette = cfg.palette;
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
  options.kroma.targets.kde = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.targets.qt.enable;
      description = "Install a KDE KColorScheme (`color-schemes/<name>.colors` + `kdeglobals`) so KF6/KDE apps like Kate, Haruna, and KDE Connect follow kroma.";
    };

    manageKdeglobals = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Write `$XDG_CONFIG_HOME/kdeglobals` with the kroma color scheme (disable if Plasma manages `kdeglobals`).";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasXdgData {
      xdg.data.files = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
        "color-schemes/${cfg.name}.colors".source = lib.mkDefault schemeFile;
      };
    })

    (lib.mkIf (cfg.enable && cfg.palette != null && t.enable && t.manageKdeglobals) {
      # Copy as a writable 0644 file so KF6 apps / kwriteconfig6 can update global state cleanly.
      xdg.config.files."kdeglobals" = {
        source = lib.mkDefault kdeglobalsFile;
        type = lib.mkDefault "copy";
        permissions = lib.mkDefault "0644";
      };
    })
  ];
}
