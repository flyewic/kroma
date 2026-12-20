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
  mainSettings =
    lib.optionalAttrs (cfg.fonts.monospace.name != null) {
      font = lib.mkDefault "${cfg.fonts.monospace.name}:size=${toString cfg.fonts.sizes.popups}";
    }
    // lib.optionalAttrs (cfg.icons.active != null) {
      icon-theme = lib.mkDefault cfg.icons.active;
    };
in
{
  options.kroma.targets.fuzzel.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && rumEnabled;
    description = "Theme `rum.programs.fuzzel` (colors, font, and icon theme).";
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
      // lib.optionalAttrs (mainSettings != { }) {
        main = mainSettings;
      }
    );
  };
}
