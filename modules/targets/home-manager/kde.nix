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

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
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
      default = cfg.targets.qt.enable && isLinux;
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
          run ${pkgs.coreutils}/bin/install -Dm0644 ${lib.escapeShellArg kdeglobalsFile} "$target"
        '';
      };
    })

    (lib.mkIf
      (!hasHomeActivation && cfg.enable && cfg.palette != null && t.enable && t.manageKdeglobals)
      {
        xdg.configFile."kdeglobals".source = lib.mkOverride 1100 kdeglobalsFile;
      }
    )
  ];
}
