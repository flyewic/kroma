{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? foot;
  rumEnabled = hasRum && config.rum.programs.foot.enable;
  t = cfg.targets.foot;

  colorSection = if cfg.polarity == "dark" then "colors-dark" else "colors-light";
  colorsAttrs = lib.mapAttrs (_: lib.mkDefault) (
    kromaLib.targets.mkFootColors cfg.palette
    // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
      alpha = cfg.opacity.terminal;
    }
  );
in
{
  options.kroma.targets.foot.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.foot` (colors + monospace font) using foot 1.28+ `colors-dark`/`colors-light`.";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.foot.settings = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) (
      {
        ${colorSection} = colorsAttrs;
      }
      // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        main.font = lib.mkDefault "${cfg.fonts.monospace.name}:size=${toString cfg.fonts.sizes.terminal}";
      }
    );
  };
}
