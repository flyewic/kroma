{ lib, common }:
let
  mkFootColors =
    palette:
    let
      s = palette.semantic;
      a = palette.ansi;
      indexed =
        prefix: group:
        builtins.listToAttrs (
          lib.imap0 (i: n: lib.nameValuePair "${prefix}${toString i}" group.${n}) common.ansiNames
        );
    in
    {
      background = s.bg;
      foreground = s.fg;
      cursor = "${s.cursorText} ${s.cursor}";
      selection-foreground = s.selectionFg;
      selection-background = s.selectionBg;
    }
    // indexed "regular" a.normal
    // indexed "bright" a.bright;

  mkKittyColors =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
    in
    {
      background = s.bg;
      foreground = s.fg;
      inherit (s) cursor;
      cursor_text_color = s.cursorText;
      selection_background = s.selectionBg;
      selection_foreground = s.selectionFg;
      active_tab_background = s.accent;
      active_tab_foreground = s.onAccent;
      inactive_tab_background = s.surfaceContainerLow;
      inactive_tab_foreground = s.fgMuted;
      tab_bar_background = s.surfaceContainerLow;
    }
    // builtins.listToAttrs (
      lib.imap0 (i: c: lib.nameValuePair "color${toString i}" c) (common.ansiList a)
    );

  mkGhosttyTheme =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
    in
    {
      background = s.bg;
      foreground = s.fg;
      cursor-color = s.cursor;
      cursor-text = s.cursorText;
      selection-background = s.selectionBg;
      selection-foreground = s.selectionFg;
      palette = lib.imap0 (i: c: "${toString i}=${c}") (common.ansiList a);
    };

  mkAlacrittyColors =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
    in
    {
      primary = {
        background = s.bg;
        foreground = s.fg;
      };
      cursor = {
        text = s.cursorText;
        inherit (s) cursor;
      };
      selection = {
        text = s.selectionFg;
        background = s.selectionBg;
      };
      inherit (a) normal;
      inherit (a) bright;
    };

  mkHerdrTheme =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
    in
    {
      background = s.bg;
      foreground = s.fg;
      selection = s.selectionBg;
      cursor = s.accent;
      ansi = common.ansiList a;
      colors = {
        background = s.bg;
        foreground = s.fg;
        canvas = s.surfaceContainerLow;
        inherit (s) surface;
        chrome = s.surface;
        popover = s.surfaceContainer;
        raised = s.surfaceContainer;
        inherit (s) hover;
        selected = s.selectionBg;
        inherit (s) border;
        input = s.surfaceElevated;
        muted = s.fgMuted;
        dim = s.fgSubtle;
        inherit (s) accent;
        accent_foreground = s.onAccent;
        solid = s.accent;
        solid_foreground = s.onAccent;
        selection = s.selectionBg;
        ring = s.accent;
        working = s.accent;
        blocked = s.error;
        done = s.success;
        idle = s.fgMuted;
        unknown = s.fgSubtle;
      };
    };
in
{
  inherit
    mkFootColors
    mkKittyColors
    mkGhosttyTheme
    mkAlacrittyColors
    mkHerdrTheme
    ;
}
