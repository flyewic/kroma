{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? alacritty;
  rumEnabled = hasRum && config.rum.programs.alacritty.enable;
  t = cfg.targets.alacritty;
  c = kromaLib.targets.mkAlacrittyColors cfg.palette;
in
{
  options.kroma.targets.alacritty.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.alacritty` (colors, font, and opacity).";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.alacritty.settings = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) (
      {
        colors = {
          primary = lib.mapAttrs (_: lib.mkDefault) c.primary;
          cursor = lib.mapAttrs (_: lib.mkDefault) c.cursor;
          selection = lib.mapAttrs (_: lib.mkDefault) c.selection;
          normal = lib.mapAttrs (_: lib.mkDefault) c.normal;
          bright = lib.mapAttrs (_: lib.mkDefault) c.bright;
        };
      }
      // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        font = {
          normal.family = lib.mkDefault cfg.fonts.monospace.name;
          bold.family = lib.mkDefault cfg.fonts.monospace.name;
          italic.family = lib.mkDefault cfg.fonts.monospace.name;
          bold_italic.family = lib.mkDefault cfg.fonts.monospace.name;
          size = lib.mkDefault cfg.fonts.sizes.terminal;
        };
      }
      // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
        window.opacity = lib.mkDefault cfg.opacity.terminal;
      }
    );
  };
}
