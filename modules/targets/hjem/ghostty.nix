{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? ghostty;
  rumEnabled = hasRum && config.rum.programs.ghostty.enable;
  t = cfg.targets.ghostty;
in
{
  options.kroma.targets.ghostty.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.ghostty` via `themes.<name>` plus font and opacity defaults.";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.ghostty = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      themes.${cfg.name} = lib.mapAttrs (_: lib.mkDefault) (kromaLib.targets.mkGhosttyTheme cfg.palette);
      settings = {
        theme = lib.mkDefault cfg.name;
      }
      // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        font-family = lib.mkDefault cfg.fonts.monospace.name;
        font-size = lib.mkDefault cfg.fonts.sizes.terminal;
      }
      // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
        background-opacity = lib.mkDefault cfg.opacity.terminal;
      };
    };
  };
}
