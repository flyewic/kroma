{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.micro;
  schemeFile = pkgs.writeText "kroma-${cfg.name}.micro" (
    kromaLib.targets.mkMicroColorscheme cfg.palette
  );
in
{
  options.kroma.targets.micro.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Install a Micro editor colorscheme at `$XDG_CONFIG_HOME/micro/colorschemes/<name>.micro`.";
  };

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    xdg.config.files."micro/colorschemes/${cfg.name}.micro".source = lib.mkDefault schemeFile;
  };
}
