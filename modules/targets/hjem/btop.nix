{ kromaLib }:
{
  config,
  lib,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.btop;
in
{
  options.kroma.targets.btop.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable;
    description = "Install a btop theme at `$XDG_CONFIG_HOME/btop/themes/<name>.theme`.";
  };

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    xdg.config.files."btop/themes/${cfg.name}.theme".text = lib.mkDefault (
      kromaLib.targets.mkBtopTheme cfg.palette
    );
  };
}
