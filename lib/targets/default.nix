{
  lib,
  colors,
  spliceLib,
}:
let
  common = import ./_common.nix { inherit lib colors; };
  renderer = import ./renderer.nix {
    inherit
      lib
      colors
      spliceLib
      common
      ;
  };
  templates = import ./templates.nix {
    inherit lib common;
    inherit (renderer) mkRenderer;
  };
  terminals = import ./terminals.nix { inherit lib common; };
  desktop = import ./desktop.nix { inherit lib colors common; };
  tui = import ./tui.nix { inherit lib; };
  boot = import ./boot.nix { inherit lib; };
  yazi = import ./yazi.nix;
  zed = import ./zed.nix { inherit lib colors; };
  opencode = import ./opencode.nix { inherit lib colors; };
in
renderer // templates // terminals // desktop // tui // boot // yazi // zed // opencode
