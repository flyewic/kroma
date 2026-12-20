{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? starship;
  rumEnabled = hasRum && config.rum.programs.starship.enable;
  t = cfg.targets.starship;
  paletteName = builtins.replaceStrings [ "-" " " ] [ "_" "_" ] cfg.name;
in
{
  options.kroma.targets.starship.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Register a kroma color palette in `rum.programs.starship.settings.palettes`.";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.starship.settings = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      palette = lib.mkDefault paletteName;
      palettes.${paletteName} = lib.mapAttrs (_: lib.mkDefault) (
        kromaLib.targets.mkStarshipPalette cfg.palette
      );
    };
  };
}
