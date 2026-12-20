{ kromaLib }:
{ config, lib, ... }:
let
  cfg = config.kroma;
  t = cfg.targets.console;
in
{
  options.kroma.targets.console.enable = lib.mkOption {
    type = lib.types.bool;
    default = cfg.autoEnable;
    description = "Apply kroma palette to the Linux virtual console (`console.colors`).";
  };

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    console.colors = lib.mkDefault (kromaLib.targets.mkConsoleColors cfg.palette);
  };
}
