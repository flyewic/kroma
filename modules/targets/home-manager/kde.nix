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
  hasHomeActivation = options ? home && options.home ? activation;
  configHomeExpr =
    if options ? xdg && options.xdg ? configHome then
      lib.escapeShellArg config.xdg.configHome
    else
      ''"''${XDG_CONFIG_HOME:-$HOME/.config}"'';

  entryAfterWriteBoundary =
    script:
    if lib ? hm && lib.hm ? dag then
      lib.hm.dag.entryAfter [ "writeBoundary" ] script
    else
      {
        data = script;
        before = [ ];
        after = [ "writeBoundary" ];
      };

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
      description = "Write `$XDG_CONFIG_HOME/kdeglobals` as a writable copy with the kroma color scheme.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs hasXdgData {
      xdg.dataFile = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
        "color-schemes/${cfg.name}.colors".source = lib.mkOverride 1100 schemeFile;
      };
    })

    # Copy `kdeglobals` as a writable 0644 file via activation so KF6 apps / kwriteconfig6
    # can update global state without failing on a read-only /nix/store symlink.
    (lib.optionalAttrs hasHomeActivation {
      home.activation = lib.mkIf (cfg.enable && cfg.palette != null && t.enable && t.manageKdeglobals) {
        kromaKdeglobals = entryAfterWriteBoundary ''
          target=${configHomeExpr}/kdeglobals
          if [ -L "$target" ]; then
            run ${pkgs.coreutils}/bin/rm -f "$target"
          fi
          run ${pkgs.coreutils}/bin/install -Dm0644 ${lib.escapeShellArg schemeFile} "$target"
        '';
      };
    })

    (lib.mkIf
      (!hasHomeActivation && cfg.enable && cfg.palette != null && t.enable && t.manageKdeglobals)
      {
        xdg.configFile."kdeglobals".source = lib.mkOverride 1100 schemeFile;
      }
    )
  ];
}
