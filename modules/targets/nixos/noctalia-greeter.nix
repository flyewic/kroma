{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasGreeter =
    options ? services
    && options.services ? displayManager
    && options.services.displayManager ? noctalia-greeter;
  greeterEnabled = hasGreeter && config.services.displayManager.noctalia-greeter.enable;
  t = cfg.targets.noctalia-greeter;
  fontName =
    if cfg.fonts.sansSerif.name != null then cfg.fonts.sansSerif.name else cfg.fonts.monospace.name;
in
{
  options.kroma.targets.noctalia-greeter.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && greeterEnabled;
    description = "Theme `services.displayManager.noctalia-greeter` with the kroma palette.";
  };

  config = lib.optionalAttrs hasGreeter {
    services.displayManager.noctalia-greeter.settings.appearance =
      lib.mkIf (cfg.enable && cfg.palette != null && t.enable)
        (
          {
            scheme = lib.mkDefault "Synced";
            theme_mode = lib.mkDefault cfg.polarity;
            palette = lib.mapAttrs (_: lib.mkDefault) (kromaLib.targets.mkNoctaliaGreeterPalette cfg.palette);
          }
          // lib.optionalAttrs (fontName != null) {
            font_family = lib.mkDefault fontName;
          }
        );
  };
}
