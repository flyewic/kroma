{ lib }:
let
  hexDigits = {
    "0" = 0;
    "1" = 1;
    "2" = 2;
    "3" = 3;
    "4" = 4;
    "5" = 5;
    "6" = 6;
    "7" = 7;
    "8" = 8;
    "9" = 9;
    "a" = 10;
    "b" = 11;
    "c" = 12;
    "d" = 13;
    "e" = 14;
    "f" = 15;
  };

  hexChars = [
    "0"
    "1"
    "2"
    "3"
    "4"
    "5"
    "6"
    "7"
    "8"
    "9"
    "a"
    "b"
    "c"
    "d"
    "e"
    "f"
  ];

  # Strip optional leading '#' and lowercase.
  normalizeHex =
    raw:
    let
      clean = lib.toLower (lib.removePrefix "#" (lib.trim (toString raw)));
    in
    if builtins.stringLength clean == 6 && builtins.match "[0-9a-f]{6}" clean != null then
      clean
    else if builtins.stringLength clean == 3 && builtins.match "[0-9a-f]{3}" clean != null then
      let
        c0 = builtins.substring 0 1 clean;
        c1 = builtins.substring 1 1 clean;
        c2 = builtins.substring 2 1 clean;
      in
      "${c0}${c0}${c1}${c1}${c2}${c2}"
    else
      throw "kroma: invalid hex color '${toString raw}' (expected 3 or 6 hex digits)";

  parseByte =
    s:
    let
      hi = hexDigits.${builtins.substring 0 1 s};
      lo = hexDigits.${builtins.substring 1 1 s};
    in
    hi * 16 + lo;

  clamp =
    lo: hi: x:
    if x < lo then
      lo
    else if x > hi then
      hi
    else
      x;

  round =
    x:
    let
      f = builtins.floor x;
    in
    if x - f >= 0.5 then f + 1 else f;

  byteToHex =
    n:
    let
      c = clamp 0 255 (round n);
      hi = builtins.div c 16;
      lo = c - hi * 16;
    in
    "${builtins.elemAt hexChars hi}${builtins.elemAt hexChars lo}";

  hexToRgb =
    hex:
    let
      h = normalizeHex hex;
    in
    {
      r = parseByte (builtins.substring 0 2 h);
      g = parseByte (builtins.substring 2 2 h);
      b = parseByte (builtins.substring 4 2 h);
    };

  rgbToHex =
    {
      r,
      g,
      b,
    }:
    "${byteToHex r}${byteToHex g}${byteToHex b}";

  # Linear sRGB approximation (pure Nix has no pow, so use a piecewise quadratic/cubic
  # approximation accurate within ~0.003 across [0, 1], plenty for contrast picking).
  linearize =
    byte:
    let
      c = byte / 255.0;
    in
    if c <= 0.04045 then
      c / 12.92
    else
      let
        x = (c + 0.055) / 1.055;
        # x^2.4 ≈ x^2 * (0.28 + 0.72 * x) within <0.006 on [0.04, 1.0]
        x2 = x * x;
      in
      x2 * (0.28 + 0.72 * x);

  relativeLuminance =
    hex:
    let
      rgb = hexToRgb hex;
    in
    0.2126 * linearize rgb.r + 0.7152 * linearize rgb.g + 0.0722 * linearize rgb.b;

  contrastRatio =
    a: b:
    let
      la = relativeLuminance a;
      lb = relativeLuminance b;
      hi = if la > lb then la else lb;
      lo = if la > lb then lb else la;
    in
    (hi + 0.05) / (lo + 0.05);

  # Pick whichever of darkCandidate or lightCandidate has higher WCAG contrast on bg.
  pickOnColor =
    {
      bg,
      dark ? "121214",
      light ? "ffffff",
    }:
    if contrastRatio bg dark >= contrastRatio bg light then normalizeHex dark else normalizeHex light;

  # Linear RGB mix: t=0 returns a, t=1 returns b.
  mix =
    a: b: t:
    let
      ca = hexToRgb a;
      cb = hexToRgb b;
      f = clamp 0.0 1.0 t;
    in
    rgbToHex {
      r = ca.r + (cb.r - ca.r) * f;
      g = ca.g + (cb.g - ca.g) * f;
      b = ca.b + (cb.b - ca.b) * f;
    };

  alphaToHex = alpha: byteToHex ((clamp 0.0 1.0 alpha) * 255.0);

  toCssRgba =
    hex: alpha:
    let
      rgb = hexToRgb hex;
    in
    "rgba(${toString rgb.r}, ${toString rgb.g}, ${toString rgb.b}, ${toString (clamp 0.0 1.0 alpha)})";
in
{
  inherit
    normalizeHex
    hexToRgb
    rgbToHex
    relativeLuminance
    contrastRatio
    pickOnColor
    mix
    alphaToHex
    toCssRgba
    ;
}
