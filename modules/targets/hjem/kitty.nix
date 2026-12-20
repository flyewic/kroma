{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? kitty;
  rumEnabled = hasRum && config.rum.programs.kitty.enable;
  t = cfg.targets.kitty;
in
{
  options.kroma.targets.kitty.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.kitty` (colors, font, and opacity).";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.kitty.settings = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) (
      lib.mapAttrs (_: lib.mkDefault) (kromaLib.targets.mkKittyColors cfg.palette)
      // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        font_family = lib.mkDefault cfg.fonts.monospace.name;
        font_size = lib.mkDefault cfg.fonts.sizes.terminal;
      }
      // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
        background_opacity = lib.mkDefault cfg.opacity.terminal;
      }
    );
  };
}
