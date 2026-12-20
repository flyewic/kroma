{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.btop;
  themeFile = pkgs.writeText "kroma-${cfg.name}-btop.theme" (
    kromaLib.targets.mkBtopTheme {
      palette = cfg.palette;
      opacity = cfg.opacity.terminal;
    }
  );
in
{
  options.kroma.targets.btop.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Install a btop theme at `$XDG_CONFIG_HOME/btop/themes/<name>.theme`. Opt-in because Hjem cannot detect whether btop is installed.";
  };

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    xdg.config.files."btop/themes/${cfg.name}.theme".source = lib.mkDefault themeFile;
  };
}
