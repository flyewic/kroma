{ lib, colors }:
let
  ansiNames = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "white"
  ];

  ansiList = a: (map (n: a.normal.${n}) ansiNames) ++ (map (n: a.bright.${n}) ansiNames);

  # Derived Material-style container tokens (matching Noctalia's 30% surface->accent mix).
  mkContainers =
    palette:
    let
      isDark = palette.polarity == "dark";
      s = palette.semantic;
      darkOn = palette.darkOn or s.bg;
      lightOn = palette.lightOn or s.fgBrightest;

      mkPair =
        role: accent:
        let
          bg = colors.mix s.surface accent 0.30;
          capRole = lib.toUpper (builtins.substring 0 1 role) + builtins.substring 1 (-1) role;
        in
        {
          "${role}Container" = bg;
          "on${capRole}Container" = colors.pickOnColor {
            inherit bg;
            dark = darkOn;
            light = lightOn;
          };
        };
    in
    lib.concatMapAttrs mkPair {
      primary = s.accent;
      inherit (s) secondary;
      inherit (s) tertiary;
      inherit (s) error;
    }
    // {
      surfaceContainerHigh = colors.mix s.surfaceContainer s.fg (if isDark then 0.06 else 0.05);
      surfaceContainerHighest = colors.mix s.surfaceContainer s.fg (if isDark then 0.12 else 0.10);
    };

  # Shared Material 3 base color roles used by Noctalia, Noctalia Greeter, and Luciole.
  mkMaterialBase =
    palette:
    let
      s = palette.semanticWithHash;
    in
    {
      primary = s.accent;
      on_primary = s.onAccent;
      inherit (s) secondary;
      on_secondary = s.onSecondary;
      inherit (s) tertiary;
      on_tertiary = s.onTertiary;
      inherit (s) error;
      on_error = s.onError;
      inherit (s) surface;
      on_surface = s.fg;
      on_surface_variant = s.fgMuted;
      inherit (s) hover;
      on_hover = s.onHover;
    };

  renderTemplate =
    mkRenderer: file: palette:
    (mkRenderer { inherit palette; }).renderFile file;

  renderNamedTemplate =
    mkRenderer: file:
    {
      palette,
      name ? palette.name,
    }:
    (mkRenderer { inherit palette name; }).renderFile file;
in
{
  inherit
    ansiNames
    ansiList
    mkContainers
    mkMaterialBase
    renderTemplate
    renderNamedTemplate
    ;
}
