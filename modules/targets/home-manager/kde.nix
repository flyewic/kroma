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
  hasXdgData = options ? xdg && options.xdg ? dataFile;

  schemeFile = pkgs.writeText "kroma-${cfg.name}.colors" (
    kromaLib.targets.mkKdeColorScheme {
      palette = cfg.palette;
      inherit (cfg) name;
    }
  );
in
{
  options.kroma.targets.kde = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.targets.qt.enable;
      description = "Install a KDE KColorScheme (`color-schemes/<name>.colors` + `kdeglobals`).";
    };

    manageKdeglobals = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Write `$XDG_CONFIG_HOME/kdeglobals` with the kroma color scheme.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasXdgData {
      xdg.dataFile."color-schemes/${cfg.name}.colors".source = lib.mkIf (
        cfg.enable && cfg.palette != null && t.enable
      ) (lib.mkDefault schemeFile);
    })

    (lib.mkIf (cfg.enable && cfg.palette != null && t.enable && t.manageKdeglobals) {
      xdg.configFile."kdeglobals".source = lib.mkDefault schemeFile;
    })
  ];
}
