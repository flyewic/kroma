{ config, lib, ... }:
let
  cfg = config.kroma;
  t = cfg.targets.fontconfig;
  f = cfg.fonts;

  fontPackages = lib.filter (p: p != null) [
    f.monospace.package
    f.sansSerif.package
    f.serif.package
    f.emoji.package
  ];
in
{
  options.kroma.targets.fontconfig.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable;
    description = "Install configured kroma fonts and set fontconfig defaults.";
  };

  config = lib.mkIf (cfg.enable && t.enable) {
    fonts = {
      packages = fontPackages;
      fontconfig.defaultFonts =
        lib.optionalAttrs (f.monospace.name != null) {
          monospace = lib.mkOrder 600 [ f.monospace.name ];
        }
        // lib.optionalAttrs (f.sansSerif.name != null) {
          sansSerif = lib.mkOrder 600 [ f.sansSerif.name ];
        }
        // lib.optionalAttrs (f.serif.name != null) {
          serif = lib.mkOrder 600 [ f.serif.name ];
        }
        // lib.optionalAttrs (f.emoji.name != null) {
          emoji = lib.mkOrder 600 [ f.emoji.name ];
        };
    };
  };
}
