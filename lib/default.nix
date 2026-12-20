{ lib, spliceLib }:
let
  colors = import ./colors.nix { inherit lib; };
  palette = import ./palette.nix { inherit lib colors; };
  palettes = import ./palettes.nix;
  targets = import ./targets.nix { inherit lib colors spliceLib; };
in
{
  inherit
    colors
    palette
    palettes
    targets
    ;

  inherit (palette)
    mkPalette
    fromBase16Yaml
    isYamlPath
    resolveScheme
    normalizeHex
    ;
  inherit (colors)
    hexToRgb
    rgbToHex
    mix
    relativeLuminance
    contrastRatio
    pickOnColor
    alphaToHex
    toCssRgba
    ;
  inherit (targets) mkTemplateVars mkRenderer;
}
