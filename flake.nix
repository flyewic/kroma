{
  description = "Declarative, composable theming for NixOS, Hjem, and hjem-rum";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-splice = {
      url = "github:flyewic/nix-splice";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-splice,
    }:
    let
      inherit (nixpkgs) lib;
      spliceLib = nix-splice.lib;
      kromaLib = import ./lib { inherit lib spliceLib; };
      homeManagerModule = import ./modules/home-manager.nix { inherit kromaLib spliceLib; };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;
    in
    {
      lib = kromaLib;

      nixosModules.default = import ./modules/nixos.nix { inherit kromaLib spliceLib; };
      hjemModules.default = import ./modules/hjem.nix { inherit kromaLib spliceLib; };
      homeManagerModules.default = homeManagerModule;
      homeModules.default = homeManagerModule;

      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tests = import ./tests {
            inherit
              lib
              pkgs
              kromaLib
              spliceLib
              self
              ;
          };
        in
        {
          tests =
            if tests == [ ] then
              pkgs.runCommand "kroma-tests" { } "touch $out"
            else
              throw "kroma test failures:\n${lib.generators.toPretty { } tests}";
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
