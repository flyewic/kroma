{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  commonQt = import ../_common/qt.nix;
  cfg = config.kroma;
  t = cfg.targets.qt;
  core = commonQt.mkCore {
    inherit
      kromaLib
      lib
      pkgs
      cfg
      t
      ;
  };
in
{
  options.kroma.targets.qt = commonQt.mkOptions {
    inherit lib;
    enableDefault = cfg.autoEnable;
  };

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    xdg.config.files = {
      "qt5ct/qt5ct.conf".source = lib.mkDefault core.qtctConfFile;
      "qt6ct/qt6ct.conf".source = lib.mkDefault core.qtctConfFile;
      "qt5ct/colors/${cfg.name}.conf".source = lib.mkDefault core.colorsFile;
      "qt6ct/colors/${cfg.name}.conf".source = lib.mkDefault core.colorsFile;
    };
  };
}
