{
  pkgs,
  kromaLib,
  fixtures,
}:
{
  testFromBase16Yaml = {
    expr =
      let
        yamlScheme = kromaLib.fromBase16Yaml ./fixtures/sample-base16.yaml;
        lightYamlDrv = pkgs.writeText "light-test.yaml" ''
          name: "Test Light YAML"
          variant: "light"
        '';
        yamlPalette = kromaLib.mkPalette { scheme = ./fixtures/sample-base16.yaml; };
      in
      {
        inherit (yamlScheme) base00 base0D base0F;
        yamlNameParsed = yamlPalette.name;
        drvRecognizedAsYaml = kromaLib.isYamlPath lightYamlDrv;
      };
    expected = {
      base00 = "1a1a1e";
      base0D = "5197ed";
      base0F = "d9739f";
      yamlNameParsed = "Sample Dark";
      drvRecognizedAsYaml = true;
    };
  };

  testPalettePolarityContrastAndOverrides = {
    expr =
      let
        overridden = kromaLib.mkPalette {
          scheme = kromaLib.palettes.dark-discord;
          # Override accent to near-black; onAccent must recompute to light.
          semantic.accent = "18181b";
        };
        tokyo = kromaLib.mkPalette { scheme = kromaLib.palettes.tokyo-night; };
      in
      {
        lightPolarityAuto = fixtures.lightPalette.polarity;
        # Light scheme has dark blue accent (needs light text) and bright yellow warning (needs dark text).
        lightOnAccent = fixtures.lightPalette.semantic.onAccent;
        lightOnWarning = fixtures.lightPalette.semantic.onWarning;
        recomputedOnAccent = overridden.semantic.onAccent;
        tokyoNormalMagenta = tokyo.ansi.normal.magenta;
        darkDiscordNormalMagenta = fixtures.darkDiscord.ansi.normal.magenta;
      };
    expected = {
      lightPolarityAuto = "light";
      lightOnAccent = "fbf1c7";
      lightOnWarning = "1d2021";
      recomputedOnAccent = "ffffff";
      tokyoNormalMagenta = "bb9af7";
      darkDiscordNormalMagenta = "d9739f";
    };
  };
}
