{
  lib,
  colors,
  spliceLib,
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
      toRgbCsv = rgb: "${toString rgb.r},${toString rgb.g},${toString rgb.b}";
      hexToRgbCsv = hex: toRgbCsv (colors.hexToRgb hex);

      darkOn = palette.darkOn or s.bg;
      lightOn = palette.lightOn or s.fgBrightest;

      # Derived Material-style container tokens (matching Noctalia's 30% surface->accent mix).
      mkContainer = accent: colors.mix s.surface accent 0.30;
      containers = {
        primaryContainer = mkContainer s.accent;
        onPrimaryContainer = colors.pickOnColor {
          bg = mkContainer s.accent;
          dark = darkOn;
          light = lightOn;
        };
        secondaryContainer = mkContainer s.secondary;
        onSecondaryContainer = colors.pickOnColor {
          bg = mkContainer s.secondary;
          dark = darkOn;
          light = lightOn;
        };
        tertiaryContainer = mkContainer s.tertiary;
        onTertiaryContainer = colors.pickOnColor {
          bg = mkContainer s.tertiary;
          dark = darkOn;
          light = lightOn;
        };
        errorContainer = mkContainer s.error;
        onErrorContainer = colors.pickOnColor {
          bg = mkContainer s.error;
          dark = darkOn;
          light = lightOn;
        };
        surfaceContainerHigh = colors.mix s.surfaceContainer s.fg (if isDark then 0.06 else 0.05);
        surfaceContainerHighest = colors.mix s.surfaceContainer s.fg (if isDark then 0.12 else 0.10);
      };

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
    {
      inherit name kdlName containers;
      btopMainBg = if (opacity.terminal or 1.0) < 1.0 then "" else "#${s.bg}";
      containersWithHash = lib.mapAttrs (_: v: "#${v}") containers;
      rgbCsv =
        lib.mapAttrs (_: toRgbCsv) palette.semanticRgb // lib.mapAttrs (_: hexToRgbCsv) kdeSelection;
      inherit (palette)
        polarity
        base00
        base01
        base02
        base03
        base04
        base05
        base06
        base07
        base08
        base09
        base0A
        base0B
        base0C
        base0D
        base0E
        base0F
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

  # Noctalia Shell v5 Format 2 custom palette JSON attrset.
  mkNoctaliaPalette =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
      mode = {
        primary = s.accent;
        on_primary = s.onAccent;
        secondary = s.secondary;
        on_secondary = s.onSecondary;
        tertiary = s.tertiary;
        on_tertiary = s.onTertiary;
        error = s.error;
        on_error = s.onError;
        surface = s.surface;
        on_surface = s.fg;
        surface_container = s.surfaceContainer;
        on_surface_variant = s.fgMuted;
        outline_variant = s.border;
        hover = s.hover;
        on_hover = s.onHover;
        terminal = {
          normal = a.normal;
          bright = a.bright;
          foreground = s.fg;
          background = s.bg;
          cursor = s.cursor;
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
    {
      primary = s.accent;
      on_primary = s.onAccent;
      secondary = s.secondary;
      on_secondary = s.onSecondary;
      tertiary = s.tertiary;
      on_tertiary = s.onTertiary;
      error = s.error;
      on_error = s.onError;
      surface = s.surface;
      on_surface = s.fg;
      surface_variant = s.surfaceContainer;
      on_surface_variant = s.fgMuted;
      outline = s.border;
      shadow = s.shadow;
      hover = s.hover;
      on_hover = s.onHover;
    };

  mkGtkCss =
    {
      palette,
      extraCss ? "",
    }:
    let
      rendered = (mkRenderer { inherit palette; }).renderFile ../templates/gtk.css;
    in
    if extraCss == "" then rendered else "${rendered}\n${extraCss}\n";

  mkQtctColors = palette: (mkRenderer { inherit palette; }).renderFile ../templates/qtct-colors.conf;

  mkBtopTheme =
    args:
    let
      isRawPalette = args ? semantic;
      palette = if isRawPalette then args else args.palette;
      opacity = if isRawPalette then 1.0 else args.opacity or 1.0;
    in
    (mkRenderer {
      inherit palette;
      opacity.terminal = opacity;
    }).renderFile
      ../templates/btop.theme;

  mkZellijTheme =
    {
      palette,
      name ? palette.name,
    }:
    (mkRenderer { inherit palette name; }).renderFile ../templates/zellij.kdl;

  mkFootColors =
    palette:
    let
      s = palette.semantic;
      a = palette.ansi;
    in
    {
      background = s.bg;
      foreground = s.fg;
      cursor = "${s.cursorText} ${s.cursor}";
      selection-foreground = s.selectionFg;
      selection-background = s.selectionBg;
      regular0 = a.normal.black;
      regular1 = a.normal.red;
      regular2 = a.normal.green;
      regular3 = a.normal.yellow;
      regular4 = a.normal.blue;
      regular5 = a.normal.magenta;
      regular6 = a.normal.cyan;
      regular7 = a.normal.white;
      bright0 = a.bright.black;
      bright1 = a.bright.red;
      bright2 = a.bright.green;
      bright3 = a.bright.yellow;
      bright4 = a.bright.blue;
      bright5 = a.bright.magenta;
      bright6 = a.bright.cyan;
      bright7 = a.bright.white;
    };

  mkKittyColors =
    palette:
    let
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
    in
    {
      background = s.bg;
      foreground = s.fg;
      cursor = s.cursor;
      cursor_text_color = s.cursorText;
      selection_background = s.selectionBg;
      selection_foreground = s.selectionFg;
      active_tab_background = s.accent;
      active_tab_foreground = s.onAccent;
      inactive_tab_background = s.surfaceContainerLow;
      inactive_tab_foreground = s.fgMuted;
      tab_bar_background = s.surfaceContainerLow;
      color0 = a.normal.black;
      color1 = a.normal.red;
      color2 = a.normal.green;
      color3 = a.normal.yellow;
      color4 = a.normal.blue;
      color5 = a.normal.magenta;
      color6 = a.normal.cyan;
      color7 = a.normal.white;
      color8 = a.bright.black;
      color9 = a.bright.red;
      color10 = a.bright.green;
      color11 = a.bright.yellow;
      color12 = a.bright.blue;
      color13 = a.bright.magenta;
      color14 = a.bright.cyan;
      color15 = a.bright.white;
    };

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
      palette = [
        "0=${a.normal.black}"
        "1=${a.normal.red}"
        "2=${a.normal.green}"
        "3=${a.normal.yellow}"
        "4=${a.normal.blue}"
        "5=${a.normal.magenta}"
        "6=${a.normal.cyan}"
        "7=${a.normal.white}"
        "8=${a.bright.black}"
        "9=${a.bright.red}"
        "10=${a.bright.green}"
        "11=${a.bright.yellow}"
        "12=${a.bright.blue}"
        "13=${a.bright.magenta}"
        "14=${a.bright.cyan}"
        "15=${a.bright.white}"
      ];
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
        cursor = s.cursor;
      };
      selection = {
        text = s.selectionFg;
        background = s.selectionBg;
      };
      normal = a.normal;
      bright = a.bright;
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

  mkYaziTheme =
    palette:
    let
      s = palette.semanticWithHash;
    in
    {
      mgr = {
        cwd.fg = s.secondary;
        find_keyword = {
          fg = s.warning;
          bold = true;
        };
        find_position.fg = s.tertiary;
        marker_copied = {
          fg = s.success;
          bg = s.success;
        };
        marker_cut = {
          fg = s.error;
          bg = s.error;
        };
        marker_marked = {
          fg = s.secondary;
          bg = s.secondary;
        };
        marker_selected = {
          fg = s.accent;
          bg = s.accent;
        };
        border_style.fg = s.border;
        count_copied = {
          fg = s.onSuccess;
          bg = s.success;
        };
        count_cut = {
          fg = s.onError;
          bg = s.error;
        };
        count_selected = {
          fg = s.onAccent;
          bg = s.accent;
        };
      };
      tabs = {
        active = {
          fg = s.onAccent;
          bg = s.accent;
        };
        inactive = {
          fg = s.fgMuted;
          bg = s.surfaceContainer;
        };
      };
      indicator = {
        current = {
          fg = s.selectionFg;
          bg = s.selectionBg;
        };
        parent = {
          fg = s.fgBright;
          bg = s.surfaceContainer;
        };
        preview = {
          underline = true;
        };
      };
      mode = {
        normal_main = {
          fg = s.onAccent;
          bg = s.accent;
          bold = true;
        };
        normal_alt = {
          fg = s.accent;
          bg = s.surfaceContainer;
        };
        select_main = {
          fg = s.onSecondary;
          bg = s.secondary;
          bold = true;
        };
        select_alt = {
          fg = s.secondary;
          bg = s.surfaceContainer;
        };
        unset_main = {
          fg = s.onError;
          bg = s.error;
          bold = true;
        };
        unset_alt = {
          fg = s.error;
          bg = s.surfaceContainer;
        };
      };
      status = {
        overall.bg = s.surfaceContainerLow;
        progress_label = {
          fg = s.fgBrightest;
          bold = true;
        };
        progress_normal = {
          fg = s.accent;
          bg = s.surfaceContainer;
        };
        progress_error = {
          fg = s.error;
          bg = s.surfaceContainer;
        };
        perm_type.fg = s.accent;
        perm_read.fg = s.warning;
        perm_write.fg = s.error;
        perm_exec.fg = s.success;
        perm_sep.fg = s.fgSubtle;
      };
      pick = {
        border.fg = s.accent;
        active.fg = s.tertiary;
        inactive.fg = s.fg;
      };
      input = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        value.fg = s.fg;
        selected.reversed = true;
      };
      cmp = {
        border.fg = s.accent;
        active = {
          fg = s.selectionFg;
          bg = s.selectionBg;
        };
        inactive.fg = s.fg;
      };
      tasks = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        hovered = {
          fg = s.selectionFg;
          bg = s.selectionBg;
        };
      };
      which = {
        mask.bg = s.surfaceContainerLow;
        cand.fg = s.secondary;
        rest.fg = s.fgMuted;
        desc.fg = s.fg;
        separator_style.fg = s.fgSubtle;
      };
      confirm = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        content.fg = s.fg;
        list.fg = s.fg;
        btn_yes = {
          fg = s.onAccent;
          bg = s.accent;
          bold = true;
        };
        btn_no.fg = s.fg;
      };
      spot = {
        border.fg = s.accent;
        title.fg = s.fgBright;
        tbl_col.fg = s.secondary;
        tbl_cell = {
          fg = s.selectionFg;
          bg = s.selectionBg;
        };
      };
      help = {
        on.fg = s.secondary;
        run.fg = s.tertiary;
        desc.fg = s.fg;
        hovered = {
          fg = s.selectionFg;
          bg = s.selectionBg;
        };
        footer.fg = s.fgMuted;
      };
      notify = {
        title_info.fg = s.info;
        title_warn.fg = s.warning;
        title_error.fg = s.error;
      };
      filetype.rules =
        let
          mkRule = mime: fg: { inherit mime fg; };
        in
        [
          (mkRule "image/*" s.secondary)
          (mkRule "video/*" s.warning)
          (mkRule "audio/*" s.warning)
          (mkRule "application/zip" s.tertiary)
          (mkRule "application/gzip" s.tertiary)
          (mkRule "application/tar" s.tertiary)
          (mkRule "application/bzip" s.tertiary)
          (mkRule "application/bzip2" s.tertiary)
          (mkRule "application/7z-compressed" s.tertiary)
          (mkRule "application/rar" s.tertiary)
          (mkRule "application/xz" s.tertiary)
          (mkRule "application/doc" s.success)
          (mkRule "application/pdf" s.success)
          (mkRule "application/rtf" s.success)
          (mkRule "application/vnd.*" s.success)
          {
            url = "*/";
            fg = s.accent;
            bold = true;
          }
          (mkRule "*" s.fg)
        ];
      # Override Yazi 26+ built-in truecolor hex icons so light/dark themes stay cohesive.
      icon =
        let
          mkDirIcon = name: text: fg: {
            inherit name text fg;
          };
          mkCondIcon = cond: text: fg: {
            "if" = cond;
            inherit text fg;
          };
        in
        {
          dirs = [
            (mkDirIcon ".config" "" s.orange)
            (mkDirIcon ".git" "" s.secondary)
            (mkDirIcon ".github" "" s.accent)
            (mkDirIcon ".npm" "" s.accent)
            (mkDirIcon "Desktop" "" s.secondary)
            (mkDirIcon "Development" "" s.secondary)
            (mkDirIcon "Documents" "" s.secondary)
            (mkDirIcon "Downloads" "" s.secondary)
            (mkDirIcon "Library" "" s.secondary)
            (mkDirIcon "Movies" "" s.secondary)
            (mkDirIcon "Music" "" s.secondary)
            (mkDirIcon "Pictures" "" s.secondary)
            (mkDirIcon "Public" "" s.secondary)
            (mkDirIcon "Videos" "" s.secondary)
          ];
          conds = [
            (mkCondIcon "orphan" "" s.fg)
            (mkCondIcon "link" "" s.fgMuted)
            (mkCondIcon "block" "" s.warning)
            (mkCondIcon "char" "" s.warning)
            (mkCondIcon "fifo" "" s.warning)
            (mkCondIcon "sock" "" s.warning)
            (mkCondIcon "sticky" "" s.warning)
            (mkCondIcon "dummy" "" s.error)
            (mkCondIcon "dir" "" s.accent)
            (mkCondIcon "exec" "" s.success)
            (mkCondIcon "!dir" "" s.fg)
          ];
        };
    };

  mkZedTheme =
    {
      palette,
      name ? palette.name,
    }:
    let
      b = palette.withHash;
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
    in
    {
      "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
      inherit name;
      author = "kroma";
      themes = [
        {
          inherit name;
          appearance = palette.polarity;
          style = {
            "background" = s.bg;
            "surface.background" = s.surfaceContainerLow;
            "elevated_surface.background" = s.surfaceContainer;
            "editor.background" = s.bg;
            "editor.gutter.background" = s.bg;
            "editor.foreground" = s.fg;
            "editor.active_line.background" = s.surfaceContainer;
            "editor.line_number" = s.fgSubtle;
            "editor.active_line_number" = s.fgBright;
            "panel.background" = s.surfaceContainerLow;
            "status_bar.background" = s.surfaceContainerLow;
            "title_bar.background" = s.surfaceContainerLow;
            "tab_bar.background" = s.surfaceContainerLow;
            "tab.active_background" = s.bg;
            "tab.inactive_background" = s.surfaceContainerLow;
            "toolbar.background" = s.bg;
            "border" = s.border;
            "border.variant" = s.borderSubtle;
            "border.focused" = s.accent;
            "border.selected" = s.accent;
            "border.transparent" = "#00000000";
            "border.disabled" = s.borderSubtle;
            "element.background" = s.surfaceContainer;
            "element.hover" = s.hover;
            "element.active" = s.selectionBg;
            "element.selected" = s.selectionBg;
            "ghost_element.hover" = s.hover;
            "ghost_element.active" = s.selectionBg;
            "ghost_element.selected" = s.selectionBg;
            "text" = s.fg;
            "text.muted" = s.fgMuted;
            "text.placeholder" = s.fgSubtle;
            "text.disabled" = s.fgSubtle;
            "text.accent" = s.accent;
            "icon" = s.fg;
            "icon.muted" = s.fgMuted;
            "icon.accent" = s.accent;
            "error" = s.error;
            "warning" = s.warning;
            "info" = s.info;
            "success" = s.success;
            "created" = s.success;
            "modified" = s.warning;
            "deleted" = s.error;
            "terminal.background" = s.bg;
            "terminal.foreground" = s.fg;
            "terminal.ansi.black" = a.normal.black;
            "terminal.ansi.red" = a.normal.red;
            "terminal.ansi.green" = a.normal.green;
            "terminal.ansi.yellow" = a.normal.yellow;
            "terminal.ansi.blue" = a.normal.blue;
            "terminal.ansi.magenta" = a.normal.magenta;
            "terminal.ansi.cyan" = a.normal.cyan;
            "terminal.ansi.white" = a.normal.white;
            "terminal.ansi.bright_black" = a.bright.black;
            "terminal.ansi.bright_red" = a.bright.red;
            "terminal.ansi.bright_green" = a.bright.green;
            "terminal.ansi.bright_yellow" = a.bright.yellow;
            "terminal.ansi.bright_blue" = a.bright.blue;
            "terminal.ansi.bright_magenta" = a.bright.magenta;
            "terminal.ansi.bright_cyan" = a.bright.cyan;
            "terminal.ansi.bright_white" = a.bright.white;
            players = [
              {
                cursor = s.cursor;
                background = s.accent;
                selection = "${s.selectionBg}cc";
              }
              {
                cursor = s.tertiary;
                background = s.tertiary;
                selection = "${s.tertiary}3d";
              }
              {
                cursor = s.secondary;
                background = s.secondary;
                selection = "${s.secondary}3d";
              }
              {
                cursor = s.success;
                background = s.success;
                selection = "${s.success}3d";
              }
              {
                cursor = s.orange;
                background = s.orange;
                selection = "${s.orange}3d";
              }
              {
                cursor = s.error;
                background = s.error;
                selection = "${s.error}3d";
              }
            ];
            syntax = {
              attribute.color = b.base0C;
              boolean.color = s.orange;
              comment = {
                color = s.fgSubtle;
                font_style = "italic";
              };
              "comment.doc" = {
                color = s.fgMuted;
                font_style = "italic";
              };
              constant.color = s.orange;
              constructor.color = s.warning;
              embedded.color = s.fg;
              emphasis = {
                color = s.fg;
                font_style = "italic";
              };
              "emphasis.strong" = {
                color = s.fgBright;
                font_weight = 700;
              };
              enum.color = s.orange;
              function.color = s.accent;
              "function.builtin".color = b.base0C;
              "function.method".color = s.accent;
              "function.special.definition".color = s.warning;
              hint = {
                color = s.fgSubtle;
                font_style = "italic";
              };
              keyword.color = s.tertiary;
              label.color = s.error;
              lifetime = {
                color = s.error;
                font_style = "italic";
              };
              link_text = {
                color = s.accent;
                font_style = "normal";
              };
              link_uri = {
                color = b.base0C;
                font_style = "italic";
              };
              number.color = s.orange;
              operator.color = b.base0C;
              predictive = {
                color = s.fgSubtle;
                font_style = "italic";
              };
              preproc.color = s.magenta;
              primary.color = s.fg;
              property.color = s.fgBright;
              punctuation.color = s.fgMuted;
              "punctuation.bracket".color = s.fgMuted;
              "punctuation.delimiter".color = s.fgMuted;
              "punctuation.list_marker".color = s.error;
              "punctuation.special".color = s.magenta;
              string.color = s.success;
              "string.escape".color = b.base0C;
              "string.regex".color = b.base0C;
              "string.special".color = s.magenta;
              "string.special.symbol".color = s.orange;
              tag.color = s.error;
              "text.literal".color = s.success;
              title = {
                color = s.accent;
                font_weight = 700;
              };
              type.color = s.warning;
              "type.builtin".color = s.warning;
              variable.color = s.fg;
              "variable.special".color = s.error;
              variant.color = s.orange;
            };
          };
        }
      ];
    };

  # Luciole 28-role TOML palette (`[colors]`, `[dark]`, `[light]`, verified against luciole 1.2.0).
  mkLuciolePalette =
    palette:
    let
      vars = mkTemplateVars { inherit palette; };
      s = palette.semanticWithHash;
      c = vars.containersWithHash;
      roles = {
        primary = s.accent;
        on_primary = s.onAccent;
        primary_container = c.primaryContainer;
        on_primary_container = c.onPrimaryContainer;
        secondary = s.secondary;
        on_secondary = s.onSecondary;
        secondary_container = c.secondaryContainer;
        on_secondary_container = c.onSecondaryContainer;
        tertiary = s.tertiary;
        on_tertiary = s.onTertiary;
        tertiary_container = c.tertiaryContainer;
        on_tertiary_container = c.onTertiaryContainer;
        error = s.error;
        on_error = s.onError;
        error_container = c.errorContainer;
        on_error_container = c.onErrorContainer;
        surface = s.surface;
        on_surface = s.fg;
        on_surface_variant = s.fgMuted;
        surface_container_low = s.surfaceContainerLow;
        surface_container = s.surfaceContainer;
        surface_container_high = c.surfaceContainerHigh;
        surface_container_highest = c.surfaceContainerHighest;
        outline_variant = s.border;
        shadow = s.shadow;
        scrim = s.shadow;
        hover = s.hover;
        on_hover = s.onHover;
      };
    in
    {
      colors = roles;
      dark = roles;
      light = roles;
    };

  mkUmbrielTheme = palette: (mkRenderer { inherit palette; }).renderFile ../templates/umbriel.toml;

  mkKdeColorScheme =
    {
      palette,
      name ? palette.name,
    }:
    (mkRenderer { inherit palette name; }).renderFile ../templates/kde.colors;

  mkMicroColorscheme = palette: (mkRenderer { inherit palette; }).renderFile ../templates/micro.micro;

  mkStarshipPalette =
    palette:
    let
      s = palette.semanticWithHash;
    in
    {
      blue = s.accent;
      cyan = s.secondary;
      green = s.success;
      yellow = s.warning;
      orange = s.orange;
      red = s.error;
      purple = s.tertiary;
      rose = s.magenta;
      magenta = s.magenta;
      muted = s.fgMuted;
      subtle = s.fgSubtle;
      fg = s.fg;
      bg = s.bg;
      accent = s.accent;
      surface = s.surfaceContainer;
      border = s.border;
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
      ansi = [
        a.normal.black
        a.normal.red
        a.normal.green
        a.normal.yellow
        a.normal.blue
        a.normal.magenta
        a.normal.cyan
        a.normal.white
        a.bright.black
        a.bright.red
        a.bright.green
        a.bright.yellow
        a.bright.blue
        a.bright.magenta
        a.bright.cyan
        a.bright.white
      ];
      colors = {
        background = s.bg;
        foreground = s.fg;
        canvas = s.surfaceContainerLow;
        surface = s.surface;
        chrome = s.surface;
        popover = s.surface;
        raised = s.surfaceContainer;
        hover = s.hover;
        selected = s.selectionBg;
        border = s.border;
        input = s.surfaceElevated;
        muted = s.fgMuted;
        dim = s.fgSubtle;
        accent = s.accent;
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

  mkFishColors =
    palette:
    let
      s = palette.semantic;
    in
    ''
      set -g fish_color_normal ${s.fg}
      set -g fish_color_command ${s.accent}
      set -g fish_color_keyword ${s.tertiary}
      set -g fish_color_quote ${s.success}
      set -g fish_color_redirection ${s.secondary}
      set -g fish_color_end ${s.orange}
      set -g fish_color_error ${s.error}
      set -g fish_color_param ${s.fg}
      set -g fish_color_comment ${s.fgSubtle}
      set -g fish_color_selection --background=${s.selectionBg}
      set -g fish_color_search_match --background=${s.selectionBg}
      set -g fish_color_operator ${s.secondary}
      set -g fish_color_escape ${s.magenta}
      set -g fish_color_autosuggestion ${s.fgMuted}
      set -g fish_color_cancel ${s.error}
      set -g fish_pager_color_progress ${s.fgMuted}
      set -g fish_pager_color_prefix ${s.accent}
      set -g fish_pager_color_completion ${s.fg}
      set -g fish_pager_color_description ${s.fgMuted}
      set -g fish_pager_color_selected_background --background=${s.selectionBg}
    '';

  mkFzfOpts =
    palette:
    let
      s = palette.semanticWithHash;
    in
    lib.concatStringsSep " " [
      "--color=bg+:${s.selectionBg},bg:${s.bg},spinner:${s.secondary},hl:${s.accent}"
      "--color=fg:${s.fg},header:${s.fgMuted},info:${s.tertiary},pointer:${s.accent}"
      "--color=marker:${s.success},fg+:${s.selectionFg},prompt:${s.accent},hl+:${s.accent}"
      "--color=border:${s.border}"
    ];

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
  inherit
    mkTemplateVars
    mkRenderer
    mkNoctaliaPalette
    mkNoctaliaGreeterPalette
    mkLuciolePalette
    mkUmbrielTheme
    mkKdeColorScheme
    mkMicroColorscheme
    mkStarshipPalette
    mkHerdrTheme
    mkFishColors
    mkFzfOpts
    mkGtkCss
    mkQtctColors
    mkBtopTheme
    mkZellijTheme
    mkFootColors
    mkKittyColors
    mkGhosttyTheme
    mkAlacrittyColors
    mkFuzzelColors
    mkYaziTheme
    mkZedTheme
    mkConsoleColors
    mkLimineTheme
    ;
}
