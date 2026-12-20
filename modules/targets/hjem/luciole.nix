{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.luciole;
  toml = pkgs.formats.toml { };

  paletteData = kromaLib.targets.mkLuciolePalette cfg.palette;
  paletteFile = toml.generate "kroma-${cfg.name}-luciole.toml" paletteData;
in
{
  options.kroma.targets.luciole = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a Luciole 28-role color palette at `$XDG_CONFIG_HOME/luciole/colors.toml`.";
    };

    paletteFile = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      readOnly = true;
      description = "Generated Luciole `colors.toml` derivation.";
    };
  };

  config = lib.mkMerge [
    {
      kroma.targets.luciole.paletteFile = if cfg.palette != null then paletteFile else null;
    }

    (lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      xdg.config.files."luciole/colors.toml".source = lib.mkDefault paletteFile;
    })
  ];
}
