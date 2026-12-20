{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? fuzzel;
  rumEnabled = hasRum && config.rum.programs.fuzzel.enable;
  t = cfg.targets.fuzzel;
in
{
  options.kroma.targets.fuzzel.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.fuzzel` (colors and font).";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.fuzzel.settings = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) (
      {
        colors = lib.mapAttrs (_: lib.mkDefault) (
          kromaLib.targets.mkFuzzelColors {
            palette = cfg.palette;
            opacity = cfg.opacity.popups;
          }
        );
      }
      // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        main.font = lib.mkDefault "${cfg.fonts.monospace.name}:size=${toString cfg.fonts.sizes.popups}";
      }
    );
  };
}
