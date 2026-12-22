{
  description = "Declarative, composable theming for NixOS, Hjem, hjem-rum, and Home Manager";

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

          formatting = pkgs.runCommand "kroma-formatting" { } ''
            find ${self} -name '*.nix' -print0 | xargs -0 ${pkgs.nixfmt}/bin/nixfmt --check
            touch $out
          '';

          statix = pkgs.runCommand "kroma-statix" { } ''
            ${pkgs.statix}/bin/statix check ${self}
            touch $out
          '';

          deadnix = pkgs.runCommand "kroma-deadnix" { } ''
            ${pkgs.deadnix}/bin/deadnix --fail ${self}
            touch $out
          '';
        }
      );

      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              nixfmt-tree
              statix
              deadnix
            ];
          };
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
