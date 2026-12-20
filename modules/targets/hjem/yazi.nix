{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? yazi;
  rumEnabled = hasRum && config.rum.programs.yazi.enable;
  t = cfg.targets.yazi;
in
{
  options.kroma.targets.yazi.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.yazi` via `rum.programs.yazi.theme`.";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.yazi.theme = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) (
      lib.mapAttrsRecursive (_: lib.mkDefault) (kromaLib.targets.mkYaziTheme cfg.palette)
    );
  };
}
