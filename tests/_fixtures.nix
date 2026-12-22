{
  lib,
  pkgs,
  kromaLib,
  self,
  stubs,
}:
let
  darkDiscord = kromaLib.mkPalette {
    scheme = kromaLib.palettes.dark-discord;
    name = "dark-discord";
  };

  lightScheme = {
    name = "Sample Light";
    polarity = "light";
    base00 = "fbf1c7";
    base01 = "ebdbb2";
    base02 = "d5c4a1";
    base03 = "bdae93";
    base04 = "665c54";
    base05 = "3c3836";
    base06 = "282828";
    base07 = "1d2021";
    base08 = "cc241d";
    base09 = "d65d0e";
    base0A = "f9e2af"; # bright yellow warning vs dark blue accent
    base0B = "98971a";
    base0C = "427b58";
    base0D = "076678"; # dark blue accent
    base0E = "8f3f71";
    base0F = "af3a03";
  };

  catppuccinLatteScheme = {
    name = "Catppuccin Latte";
    polarity = "light";
    base00 = "eff1f5";
    base01 = "e6e9ef";
    base02 = "ccd0da";
    base03 = "bcc0cc";
    base04 = "acb0be";
    base05 = "4c4f69";
    base06 = "dc8a78"; # non-monotonic rosewater
    base07 = "7287fd"; # non-monotonic lavender
    base08 = "d20f39";
    base09 = "fe640b";
    base0A = "df8e1d";
    base0B = "40a02b";
    base0C = "179299";
    base0D = "1e66f5";
    base0E = "8839ef";
    base0F = "dd7878";
  };

  lightPalette = kromaLib.mkPalette { scheme = lightScheme; };
  catppuccinLatte = kromaLib.mkPalette { scheme = catppuccinLatteScheme; };

  allDarkPalettes = map (s: kromaLib.mkPalette { scheme = s; }) (
    builtins.attrValues kromaLib.palettes
  );
  allPalettes = allDarkPalettes ++ [
    lightPalette
    catppuccinLatte
  ];

  fails = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;

  expectedCustomToml = ''
    [colors]
    accent = "#5197ed"
    background = "#141417"
    mode = "dark"
  '';

  evalHjem =
    modules:
    lib.evalModules {
      specialArgs = { inherit pkgs; };
      modules = [
        stubs.stubHjemBase
        self.hjemModules.default
      ]
      ++ modules;
    };

  evalNixos =
    modules:
    lib.evalModules {
      specialArgs = { inherit pkgs; };
      modules = [
        stubs.stubNixosBase
        self.nixosModules.default
      ]
      ++ modules;
    };

  evalHm =
    modules:
    lib.evalModules {
      specialArgs = { inherit pkgs; };
      modules = [
        stubs.stubHomeManager
        self.homeManagerModules.default
      ]
      ++ modules;
    };

  # Graphical NixOS host shared by NixOS and bridge tests.
  nixosGraphicalEval = evalNixos [
    stubs.stubSplice
    {
      xdg.portal.enable = true;
      services.displayManager.noctalia-greeter = {
        enable = true;
        # Partial override on greeter palette must keep sibling roles.
        settings.appearance.palette.primary = "#ff0000";
      };
      boot.loader.limine = {
        enable = true;
        style.interface.brandingColor = "ff0000";
      };
      kroma = {
        enable = true;
        name = "dark-discord";
        targets.limine.transparency = "50";
        scheme = kromaLib.palettes.dark-discord;
        semantic = {
          accent = "5197ed";
          border = "323238";
        };
        ansi.normal.red = "cb7676";
        fonts.monospace = {
          name = "JetBrainsMono Nerd Font";
          package = null;
        };
        cursor.name = "Bibata-Modern-Classic";
        templates.etc."kroma-test.toml" = ./fixtures/custom.toml;
      };
      # Normal-priority fallback font must append AFTER kroma's font (mkOrder 600).
      fonts.fontconfig.defaultFonts.monospace = [ "Symbols Nerd Font" ];
    }
  ];

  # Headless NixOS host (no portal/xserver/displayManager): gtk and qt must stay off.
  nixosHeadlessEval = evalNixos [
    {
      kroma = {
        enable = true;
        name = "dark-discord";
        scheme = kromaLib.palettes.dark-discord;
      };
    }
  ];
in
{
  inherit
    darkDiscord
    lightScheme
    catppuccinLatteScheme
    lightPalette
    catppuccinLatte
    allPalettes
    fails
    expectedCustomToml
    evalHjem
    evalNixos
    evalHm
    nixosGraphicalEval
    nixosHeadlessEval
    ;
}
