{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? zed;
  rumEnabled = hasRum && config.rum.programs.zed.enable;
  t = cfg.targets.zed;
  # Zed interprets font sizes in px; convert from kroma's pt sizes (96 / 72 = 4 / 3).
  ptToPx = pt: builtins.floor (pt * 4.0 / 3.0 + 0.5);
in
{
  options.kroma.targets.zed.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.zed` via `themes.<name>` and `settings.theme`.";
  };

  config = lib.optionalAttrs hasRum {
    rum.programs.zed = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      themes.${cfg.name} = lib.mkDefault (
        kromaLib.targets.mkZedTheme {
          palette = cfg.palette;
          name = cfg.palette.name;
        }
      );
      settings = {
        theme = lib.mkDefault {
          mode = "system";
          dark = cfg.palette.name;
          light = cfg.palette.name;
        };
      }
      // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
        buffer_font_family = lib.mkDefault cfg.fonts.monospace.name;
        buffer_font_size = lib.mkDefault (ptToPx cfg.fonts.sizes.terminal);
      }
      // lib.optionalAttrs (cfg.fonts.sansSerif.name != null) {
        ui_font_family = lib.mkDefault cfg.fonts.sansSerif.name;
        ui_font_size = lib.mkDefault (ptToPx cfg.fonts.sizes.applications);
      };
    };
  };
}
