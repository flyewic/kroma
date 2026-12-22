{
  lib,
  colors,
  spliceLib,
  common,
}:
let
  mkTemplateVars =
    {
      palette,
      name ? palette.name,
      fonts ? { },
      opacity ? { },
      cursor ? { },
    }:
    let
      isDark = palette.polarity == "dark";
      s = palette.semantic;
      kdlName = builtins.replaceStrings [ "\\" "\"" ] [ "\\\\" "\\\"" ] name;
      xmlName =
        builtins.replaceStrings
          [
            "&"
            "<"
            ">"
            "\""
            "'"
          ]
          [
            "&amp;"
            "&lt;"
            "&gt;"
            "&quot;"
            "&apos;"
          ]
          name;
      toRgbCsv = rgb: "${toString rgb.r},${toString rgb.g},${toString rgb.b}";
      hexToRgbCsv = hex: toRgbCsv (colors.hexToRgb hex);

      containers = common.mkContainers palette;

      # Contrast-safe selection colors for KDE [Colors:Selection] drawn on `accent` / shifted-accent rows.
      ensureOnAccent = role: if colors.contrastRatio s.accent role >= 4.5 then role else s.onAccent;
      kdeSelection = {
        selectionBgAlt = colors.mix s.accent s.surface 0.15;
        selectionFgInactive = colors.mix s.onAccent s.accent 0.20;
        selectionFgNegative = ensureOnAccent s.error;
        selectionFgNeutral = ensureOnAccent s.warning;
        selectionFgPositive = ensureOnAccent s.success;
        selectionFgVisited = ensureOnAccent s.tertiary;
      };
    in
    palette.base16
    // {
      inherit
        name
        kdlName
        xmlName
        containers
        ;
      btopMainBg = if (opacity.terminal or 1.0) < 1.0 then "" else "#${s.bg}";
      containersWithHash = lib.mapAttrs (_: v: "#${v}") containers;
      rgbCsv =
        lib.mapAttrs (_: toRgbCsv) palette.semanticRgb // lib.mapAttrs (_: hexToRgbCsv) kdeSelection;
      inherit (palette)
        polarity
        base16
        withHash
        rgb
        semantic
        semanticWithHash
        semanticRgb
        ansi
        ansiWithHash
        ;
      inherit isDark;
      isLight = !isDark;
      css = {
        shade = if isDark then "rgba(0, 0, 0, 0.36)" else "rgba(0, 0, 0, 0.07)";
        shadeDarker = if isDark then "rgba(0, 0, 0, 0.52)" else "rgba(0, 0, 0, 0.14)";
      };
      # Polarity-aware 3D bevel ramp satisfying Light > Midlight > Button > Mid > Dark in luminance.
      qtBevel =
        if isDark then
          {
            light = s.border;
            midlight = colors.mix s.surfaceContainer s.border 0.5;
            mid = colors.mix s.surfaceContainer s.surfaceContainerLow 0.5;
            dark = s.surfaceContainerLow;
          }
        else
          {
            light = s.surface;
            midlight = s.surfaceContainerLow;
            mid = s.surfaceElevated;
            dark = s.border;
          };
      fonts = {
        monospace = fonts.monospace.name or "monospace";
        sansSerif = fonts.sansSerif.name or "sans-serif";
        serif = fonts.serif.name or "serif";
        emoji = fonts.emoji.name or "emoji";
        sizes = {
          terminal = fonts.sizes.terminal or 12;
          applications = fonts.sizes.applications or 11;
          desktop = fonts.sizes.desktop or 10;
          popups = fonts.sizes.popups or 10;
        };
      };
      opacity = {
        terminal = opacity.terminal or 1.0;
        desktop = opacity.desktop or 1.0;
        popups = opacity.popups or 1.0;
      };
      cursor = {
        name = cursor.name or "";
        size = cursor.size or 24;
      };
    };

  mkRenderer =
    args:
    spliceLib.mkSplicer {
      prefix = args.prefix or "kroma";
      strict = args.strict or true;
      keepMarkers = args.keepMarkers or false;
      vars = mkTemplateVars args;
    };
in
{
  inherit mkTemplateVars mkRenderer;
}
