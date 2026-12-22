{ lib }:
let
  # 16 Linux virtual console colors (bare 6-hex strings).
  mkConsoleColors =
    palette:
    let
      a = palette.ansi;
    in
    [
      palette.semantic.bg
      a.normal.red
      a.normal.green
      a.normal.yellow
      a.normal.blue
      a.normal.magenta
      a.normal.cyan
      palette.semantic.fg
      a.bright.black
      a.bright.red
      a.bright.green
      a.bright.yellow
      a.bright.blue
      a.bright.magenta
      a.bright.cyan
      a.bright.white
    ];

  # Limine bootloader colors (`boot.loader.limine.style.*`, bare RRGGBB / TTRRGGBB strings).
  # In Limine, `TT` is transparency (`00` = opaque, `ff` = fully transparent).
  mkLimineTheme =
    args:
    let
      isRawPalette = args ? semantic;
      palette = if isRawPalette then args else args.palette;
      transparency = if isRawPalette then "00" else args.transparency or "00";
      s = palette.semantic;
      a = palette.ansi;
    in
    {
      backdrop = s.bg;
      interface = {
        brandingColor = s.accent;
        helpColor = s.fgMuted;
        helpColorBright = s.accent;
      };
      graphicalTerminal = {
        palette = lib.concatStringsSep ";" [
          s.bg
          a.normal.red
          a.normal.green
          a.normal.yellow
          a.normal.blue
          a.normal.magenta
          a.normal.cyan
          s.fg
        ];
        brightPalette = lib.concatStringsSep ";" [
          a.bright.black
          a.bright.red
          a.bright.green
          a.bright.yellow
          a.bright.blue
          a.bright.magenta
          a.bright.cyan
          a.bright.white
        ];
        foreground = s.fg;
        background = "${transparency}${s.bg}";
        brightForeground = s.fgBrightest;
        brightBackground = s.surfaceElevated;
      };
    };
in
{
  inherit mkConsoleColors mkLimineTheme;
}
