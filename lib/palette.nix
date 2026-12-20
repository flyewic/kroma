{ lib, colors }:
let
  inherit (colors)
    normalizeHex
    hexToRgb
    pickOnColor
    mix
    ;

  base16Keys = [
    "base00"
    "base01"
    "base02"
    "base03"
    "base04"
    "base05"
    "base06"
    "base07"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
  ];

  # Pure-Nix parser for standard tinted-theming / base16 YAML files (no IFD).
  # Handles both flat `base00: "1a1a1e"` and nested `palette:\n  base00: "#1a1a1e"`.
  fromBase16Yaml =
    path:
    let
      text = builtins.readFile path;
      lines = lib.splitString "\n" text;
      parseLine =
        line:
        let
          m = builtins.match ''^[[:space:]]*(base0[0-9A-Fa-f])[[:space:]]*:[[:space:]]*["']?#?([0-9A-Fa-f]{6})["']?[[:space:]]*(#.*)?$'' line;
        in
        if m == null then
          null
        else
          {
            name = "base0" + lib.toUpper (builtins.substring 5 1 (builtins.elemAt m 0));
            value = lib.toLower (builtins.elemAt m 1);
          };
      parsed = builtins.filter (x: x != null) (map parseLine lines);
      scheme = builtins.listToAttrs parsed;
      missing = builtins.filter (k: !(scheme ? ${k})) base16Keys;
    in
    if missing != [ ] then
      throw "kroma: base16 YAML '${toString path}' is missing keys: ${lib.concatStringsSep ", " missing}"
    else
      scheme;

  extractBase16 =
    raw:
    let
      src =
        if builtins.isPath raw || builtins.isString raw then
          fromBase16Yaml raw
        else if builtins.isAttrs raw then
          raw.palette or raw
        else
          throw "kroma: scheme must be a base16 attrset or path to a base16 YAML file";
      missing = builtins.filter (k: !(src ? ${k})) base16Keys;
    in
    if missing != [ ] then
      throw "kroma: scheme is missing base16 keys: ${lib.concatStringsSep ", " missing}"
    else
      lib.genAttrs base16Keys (k: normalizeHex src.${k});

  mkPalette =
    {
      scheme,
      polarity ? "dark",
      semantic ? { },
      ansi ? { },
      name ? (if builtins.isAttrs scheme then scheme.scheme or scheme.name or "kroma" else "kroma"),
    }:
    let
      base = extractBase16 scheme;
      isDark = polarity == "dark";

      darkOn = if isDark then base.base01 else base.base05;
      lightOn = if isDark then base.base07 else base.base00;

      # Default surface elevation:
      # Many Base16 schemes set base01 darker than base00 (e.g. sidebar) and base02
      # lighter than base00 (selection/elevated). Ensure surfaceContainer is elevated
      # away from surface (lighter in dark mode, slightly shaded in light mode).
      b00Lum = colors.relativeLuminance base.base00;
      b01Lum = colors.relativeLuminance base.base01;
      defaultSurfaceContainer =
        if isDark then
          (if b01Lum > b00Lum then base.base01 else base.base02)
        else
          (if b01Lum < b00Lum then base.base01 else base.base02);

      defaultSurfaceContainerLow =
        if isDark then
          (if b01Lum < b00Lum then base.base01 else mix base.base00 defaultSurfaceContainer 0.5)
        else
          mix base.base00 defaultSurfaceContainer 0.5;

      defaultSemantic = {
        bg = base.base00;
        bgAlt = base.base01;
        surface = base.base00;
        surfaceContainer = defaultSurfaceContainer;
        surfaceContainerLow = defaultSurfaceContainerLow;
        surfaceElevated = base.base02;

        fg = base.base05;
        fgMuted = base.base04;
        fgSubtle = base.base03;
        fgBright = base.base06;
        fgBrightest = base.base07;

        accent = base.base0D;
        onAccent = pickOnColor {
          bg = base.base0D;
          dark = darkOn;
          light = lightOn;
        };

        secondary = base.base0C;
        onSecondary = pickOnColor {
          bg = base.base0C;
          dark = darkOn;
          light = lightOn;
        };

        tertiary = base.base0E;
        onTertiary = pickOnColor {
          bg = base.base0E;
          dark = darkOn;
          light = lightOn;
        };

        error = base.base08;
        onError = pickOnColor {
          bg = base.base08;
          dark = darkOn;
          light = lightOn;
        };

        warning = base.base0A;
        success = base.base0B;
        info = base.base0D;
        orange = base.base09;
        magenta = base.base0F;

        border = mix base.base02 base.base03 0.35;
        borderSubtle = base.base02;
        shadow = "000000";

        hover = base.base02;
        onHover = pickOnColor {
          bg = base.base02;
          dark = darkOn;
          light = base.base06;
        };

        selectionBg = base.base02;
        selectionFg = base.base06;
        cursor = base.base05;
        cursorText = base.base00;
      };

      schemeSemantic = if builtins.isAttrs scheme && scheme ? semantic then scheme.semantic else { };
      mergedSemantic = lib.mapAttrs (_: normalizeHex) (defaultSemantic // schemeSemantic // semantic);

      defaultAnsi = {
        normal = {
          black = base.base01;
          red = base.base08;
          green = base.base0B;
          yellow = base.base0A;
          blue = base.base0D;
          magenta = base.base0F;
          cyan = base.base0C;
          white = base.base06;
        };
        bright = {
          black = base.base03;
          red = base.base08;
          green = base.base0B;
          yellow = base.base0A;
          blue = base.base0D;
          magenta = base.base0E;
          cyan = base.base0C;
          white = base.base07;
        };
      };

      schemeAnsi = if builtins.isAttrs scheme && scheme ? ansi then scheme.ansi else { };
      mergedAnsi = {
        normal = lib.mapAttrs (_: normalizeHex) (
          defaultAnsi.normal // (schemeAnsi.normal or { }) // (ansi.normal or { })
        );
        bright = lib.mapAttrs (_: normalizeHex) (
          defaultAnsi.bright // (schemeAnsi.bright or { }) // (ansi.bright or { })
        );
      };

      addHash = lib.mapAttrs (_: v: "#${v}");
      addRgb = lib.mapAttrs (_: hexToRgb);
    in
    base
    // {
      inherit name polarity;
      base16 = base;
      withHash = addHash base;
      rgb = addRgb base;
      semantic = mergedSemantic;
      semanticWithHash = addHash mergedSemantic;
      semanticRgb = addRgb mergedSemantic;
      ansi = mergedAnsi;
      ansiWithHash = {
        normal = addHash mergedAnsi.normal;
        bright = addHash mergedAnsi.bright;
      };
    };
in
{
  inherit
    base16Keys
    fromBase16Yaml
    mkPalette
    normalizeHex
    ;
}
