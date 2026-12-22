{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonKde = import ../_common/kde.nix;
  cfg = config.kroma;
  t = cfg.targets.kde;
  hasXdgData = options ? xdg && options.xdg ? data && options.xdg.data ? files;
  core = commonKde.mkCore {
    inherit
      kromaLib
      lib
      pkgs
      cfg
      ;
  };
  enabled = cfg.enable && cfg.palette != null && t.enable;
in
{
  options.kroma.targets.kde = commonKde.mkOptions {
    inherit lib;
    enableDefault = cfg.targets.qt.enable;
    enableDescription = "Install a KDE KColorScheme (`color-schemes/<name>.colors` + `kdeglobals`) so KF6/KDE apps like Kate, Haruna, and KDE Connect follow kroma.";
    manageDescription = "Write `$XDG_CONFIG_HOME/kdeglobals` with the kroma color scheme (disable if Plasma manages `kdeglobals`).";
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasXdgData {
      xdg.data.files = lib.mkIf enabled {
        "color-schemes/${cfg.name}.colors".source = lib.mkDefault core.schemeFile;
      };
    })

    (lib.mkIf (enabled && t.manageKdeglobals) {
      # Copy as a writable 0644 file so KF6 apps / kwriteconfig6 can update global state cleanly.
      xdg.config.files."kdeglobals" = {
        source = lib.mkDefault core.kdeglobalsFile;
        type = lib.mkDefault "copy";
        permissions = lib.mkDefault "0644";
      };
    })
  ];
}
