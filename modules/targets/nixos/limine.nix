{ kromaLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hasLimine = options ? boot && options.boot ? loader && options.boot.loader ? limine;
  limineEnabled = hasLimine && config.boot.loader.limine.enable;
  t = cfg.targets.limine;
  theme = kromaLib.targets.mkLimineTheme {
    inherit (cfg) palette;
    inherit (t) transparency;
  };
in
{
  options.kroma.targets.limine = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && limineEnabled;
      description = "Theme `boot.loader.limine.style` with the kroma palette.";
    };

    transparency = lib.mkOption {
      type = lib.types.strMatching "[0-9a-fA-F]{2}";
      default = "00";
      example = "50";
      description = "Two-digit hex transparency prefix (`TT` in Limine `TTRRGGBB`) for `term_background`. `00` is opaque, `ff` is fully transparent.";
    };
  };

  config = lib.optionalAttrs hasLimine {
    boot.loader.limine.style = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      backdrop = lib.mkDefault theme.backdrop;
      interface = lib.mapAttrs (_: lib.mkDefault) theme.interface;
      graphicalTerminal = lib.mapAttrs (_: lib.mkDefault) theme.graphicalTerminal;
    };
  };
}
