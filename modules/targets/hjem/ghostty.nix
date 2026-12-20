{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  hasRum = options ? rum && options.rum ? programs && options.rum.programs ? ghostty;
  rumEnabled = hasRum && config.rum.programs.ghostty.enable;
  t = cfg.targets.ghostty;
  # Ghostty scales pt at 96 DPI on Linux and 72 DPI on macOS.
  ghosttyFontSize =
    if pkgs.stdenv.hostPlatform.isDarwin then
      builtins.floor (cfg.fonts.sizes.terminal * 4.0 / 3.0 + 0.5)
    else
      cfg.fonts.sizes.terminal;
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
        font-size = lib.mkDefault ghosttyFontSize;
      }
      // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
        background-opacity = lib.mkDefault cfg.opacity.terminal;
      };
    };
  };
}
