{
  lib,
  colors,
  common,
}:
let
  # Noctalia Shell v5 Format 2 custom palette JSON attrset.
  mkNoctaliaPalette =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
      mode = common.mkMaterialBase palette // {
        surface_container = s.surfaceContainer;
        outline_variant = s.border;
        terminal = {
          inherit (a) normal;
          inherit (a) bright;
          foreground = s.fg;
          background = s.bg;
          inherit (s) cursor;
          cursor_text = s.cursorText;
          selection_fg = s.selectionFg;
          selection_bg = s.selectionBg;
        };
      };
    in
    {
      version = 2;
      base = palette.name;
      dark = mode;
      light = mode;
    };

  # Noctalia Greeter 16-color palette table (`surface_variant`, `outline`, `shadow`).
  mkNoctaliaGreeterPalette =
    palette:
    let
      s = palette.semanticWithHash;
    in
    common.mkMaterialBase palette
    // {
      surface_variant = s.surfaceContainer;
      outline = s.border;
      inherit (s) shadow;
    };

  # Luciole 28-role TOML palette (`[colors]`, `[dark]`, `[light]`, verified against luciole 1.2.0).
  mkLuciolePalette =
    palette:
    let
      s = palette.semanticWithHash;
      c = lib.mapAttrs (_: v: "#${v}") (common.mkContainers palette);
      roles = common.mkMaterialBase palette // {
        primary_container = c.primaryContainer;
        on_primary_container = c.onPrimaryContainer;
        secondary_container = c.secondaryContainer;
        on_secondary_container = c.onSecondaryContainer;
        tertiary_container = c.tertiaryContainer;
        on_tertiary_container = c.onTertiaryContainer;
        error_container = c.errorContainer;
        on_error_container = c.onErrorContainer;
        surface_container_low = s.surfaceContainerLow;
        surface_container = s.surfaceContainer;
        surface_container_high = c.surfaceContainerHigh;
        surface_container_highest = c.surfaceContainerHighest;
        outline_variant = s.border;
        inherit (s) shadow;
        scrim = s.shadow;
      };
    in
    {
      colors = roles;
      dark = roles;
      light = roles;
    };

  mkFuzzelColors =
    {
      palette,
      opacity ? 1.0,
    }:
    let
      s = palette.semantic;
      bgAlpha = colors.alphaToHex opacity;
    in
    {
      background = "${s.bg}${bgAlpha}";
      text = "${s.fg}ff";
      prompt = "${s.fgMuted}ff";
      placeholder = "${s.fgSubtle}ff";
      input = "${s.fgBright}ff";
      match = "${s.accent}ff";
      selection = "${s.selectionBg}ff";
      selection-text = "${s.selectionFg}ff";
      selection-match = "${s.accent}ff";
      counter = "${s.fgMuted}ff";
      border = "${s.accent}ff";
    };
in
{
  inherit
    mkNoctaliaPalette
    mkNoctaliaGreeterPalette
    mkLuciolePalette
    mkFuzzelColors
    ;
}
