{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonLib = import ../_common/lib.nix;
  commonKde = import ../_common/kde.nix;
  cfg = config.kroma;
  t = cfg.targets.kde;

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  hasXdgData = options ? xdg && options.xdg ? dataFile;
  hasHomeActivation = options ? home && options.home ? activation;
  mkWritableCopy = commonLib.mkHmWritableCopy {
    inherit
      config
      lib
      options
      pkgs
      ;
  };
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
    enableDefault = cfg.targets.qt.enable && isLinux;
    enableDescription = "Install a KDE KColorScheme (`color-schemes/<name>.colors` + `kdeglobals`).";
    manageDescription = "Write `$XDG_CONFIG_HOME/kdeglobals` as a writable copy with the kroma color scheme.";
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasXdgData {
      xdg.dataFile = lib.mkIf enabled {
        "color-schemes/${cfg.name}.colors".source = lib.mkOverride 1100 core.schemeFile;
      };
    })

    # Copy `kdeglobals` as a writable 0644 file via activation so KF6 apps / kwriteconfig6
    # can update global state without failing on a read-only /nix/store symlink.
    (lib.optionalAttrs hasHomeActivation {
      home.activation = lib.mkIf (enabled && t.manageKdeglobals) {
        kromaKdeglobals = mkWritableCopy {
          relPath = "kdeglobals";
          source = core.kdeglobalsFile;
        };
      };
    })

    (lib.mkIf (!hasHomeActivation && enabled && t.manageKdeglobals) {
      xdg.configFile."kdeglobals".source = lib.mkOverride 1100 core.kdeglobalsFile;
    })
  ];
}
