{
  lib,
  pkgs,
  kromaLib,
  self,
}:
let
  stubs = import ./_stubs.nix { inherit lib pkgs; };
  fixtures = import ./_fixtures.nix {
    inherit
      lib
      pkgs
      kromaLib
      self
      stubs
      ;
  };
in
lib.runTests (
  import ./colors.nix { inherit kromaLib fixtures; }
  // import ./palette.nix { inherit pkgs kromaLib fixtures; }
  // import ./targets.nix { inherit lib kromaLib fixtures; }
  // import ./hjem.nix {
    inherit
      lib
      pkgs
      kromaLib
      stubs
      fixtures
      ;
  }
  // import ./nixos.nix {
    inherit
      lib
      pkgs
      kromaLib
      stubs
      fixtures
      ;
  }
  // import ./home-manager.nix {
    inherit
      lib
      pkgs
      kromaLib
      stubs
      fixtures
      ;
  }
)
