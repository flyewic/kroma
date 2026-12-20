{ lib, colors }:
let
  inherit (colors)
    normalizeHex
    hexToRgb
    relativeLuminance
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
  # Handles flat or nested `palette:`, optional quotes on keys/values, and 3- or 6-digit hex.
  fromBase16Yaml =
    path:
    let
      text = builtins.readFile path;
      lines = lib.splitString "\n" text;
      parseLine =
        line:
        let
          m = builtins.match ''^[[:space:]]*["']?(base0[0-9A-Fa-f])["']?[[:space:]]*:[[:space:]]*["']?#?([0-9A-Fa-f]{3}([0-9A-Fa-f]{3})?)["']?[[:space:]]*(#.*)?$'' line;
        in
        if m == null then
          null
        else
          {
            name = "base0" + lib.toUpper (builtins.substring 5 1 (builtins.elemAt m 0));
            value = normalizeHex (builtins.elemAt m 1);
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

  darkestOf =
    list:
    builtins.foldl' (
      acc: c: if relativeLuminance c < relativeLuminance acc then c else acc
    ) (builtins.head list) (builtins.tail list);

  lightestOf =
    list:
    builtins.foldl' (
      acc: c: if relativeLuminance c > relativeLuminance acc then c else acc
    ) (builtins.head list) (builtins.tail list);

  mkPalette =
    {
      scheme,
      polarity ? (
        if builtins.isAttrs scheme then scheme.polarity or scheme.variant or "dark" else "dark"
      ),
      semantic ? { },
      ansi ? { },
      name ? (if builtins.isAttrs scheme then scheme.scheme or scheme.name or "kroma" else "kroma"),
    }:
    let
      base = extractBase16 scheme;
      isDark = polarity == "dark";

      b00Lum = relativeLuminance base.base00;
      b01Lum = relativeLuminance base.base01;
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

      schemeSemantic = if builtins.isAttrs scheme && scheme ? semantic then scheme.semantic else { };
      overrides = lib.mapAttrs (_: normalizeHex) (schemeSemantic // semantic);

      # Resolve base semantic roles first so derived `on*` contrast roles respect user overrides.
      baseSemantic = {
        bg = overrides.bg or base.base00;
        bgAlt = overrides.bgAlt or base.base01;
        surface = overrides.surface or base.base00;
        surfaceContainer = overrides.surfaceContainer or defaultSurfaceContainer;
        surfaceContainerLow = overrides.surfaceContainerLow or defaultSurfaceContainerLow;
        surfaceElevated = overrides.surfaceElevated or base.base02;

        fg = overrides.fg or base.base05;
        fgMuted = overrides.fgMuted or base.base04;
        fgSubtle = overrides.fgSubtle or base.base03;
        fgBright = overrides.fgBright or base.base06;
        fgBrightest = overrides.fgBrightest or base.base07;

        accent = overrides.accent or base.base0D;
        secondary = overrides.secondary or base.base0C;
        tertiary = overrides.tertiary or base.base0E;
        error = overrides.error or base.base08;
        warning = overrides.warning or base.base0A;
        success = overrides.success or base.base0B;
        info = overrides.info or base.base0D;
        orange = overrides.orange or base.base09;
        magenta = overrides.magenta or base.base0F;

        border = overrides.border or (mix base.base02 base.base03 0.35);
        borderSubtle = overrides.borderSubtle or base.base02;
        shadow = overrides.shadow or "000000";

        hover = overrides.hover or base.base02;
        selectionBg = overrides.selectionBg or base.base02;
        cursor = overrides.cursor or base.base05;
        cursorText = overrides.cursorText or base.base00;
      };

      # Pick extreme dark and light foreground candidates from the resolved neutral ramp
      # by luminance so schemes with non-monotonic base01/base06/base07 still get max contrast.
      neutrals = [
        baseSemantic.bg
        baseSemantic.bgAlt
        baseSemantic.surface
        baseSemantic.fg
        baseSemantic.fgBright
        baseSemantic.fgBrightest
      ];
      darkOn = darkestOf neutrals;
      lightOn = lightestOf neutrals;

      derivedOn = {
        onAccent = pickOnColor {
          bg = baseSemantic.accent;
          dark = darkOn;
          light = lightOn;
        };
        onSecondary = pickOnColor {
          bg = baseSemantic.secondary;
          dark = darkOn;
          light = lightOn;
        };
        onTertiary = pickOnColor {
          bg = baseSemantic.tertiary;
          dark = darkOn;
          light = lightOn;
        };
        onError = pickOnColor {
          bg = baseSemantic.error;
          dark = darkOn;
          light = lightOn;
        };
        onSuccess = pickOnColor {
          bg = baseSemantic.success;
          dark = darkOn;
          light = lightOn;
        };
        onWarning = pickOnColor {
          bg = baseSemantic.warning;
          dark = darkOn;
          light = lightOn;
        };
        onHover = pickOnColor {
          bg = baseSemantic.hover;
          dark = darkOn;
          light = lightOn;
        };
        selectionFg = pickOnColor {
          bg = baseSemantic.selectionBg;
          dark = darkOn;
          light = lightOn;
        };
      };

      mergedSemantic = baseSemantic // derivedOn // overrides;

      defaultAnsi = {
        normal = {
          black = base.base01;
          red = base.base08;
          green = base.base0B;
          yellow = base.base0A;
          blue = base.base0D;
          magenta = base.base0E;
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
      inherit
        name
        polarity
        darkOn
        lightOn
        ;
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
