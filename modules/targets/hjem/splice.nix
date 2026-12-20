{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.splice;
  hasSplice = options ? splice && options.splice ? vars;
in
{
  options.kroma.targets.splice.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable && hasSplice;
    description = "Expose `config.kroma.vars` as `splice.vars.kroma` when `nix-splice` is loaded.";
  };

  config = lib.optionalAttrs hasSplice {
    splice.vars.kroma = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) (
      lib.mkDefault cfg.vars
    );
  };
}
