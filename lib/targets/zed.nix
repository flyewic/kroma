{ lib, colors }:
{
  mkZedTheme =
    {
      palette,
      name ? palette.name,
    }:
    let
      b = palette.withHash;
      s = palette.semanticWithHash;
      a = palette.ansiWithHash;
      bgHex = palette.semantic.bg;
      tintBg = hex: "#${colors.mix bgHex hex 0.12}";
      tintBorder = hex: "#${colors.mix bgHex hex 0.32}";
      statusPair = role: hex: {
        "${role}" = "#${hex}";
        "${role}.background" = tintBg hex;
        "${role}.border" = tintBorder hex;
      };
      mkPlayer = c: {
        cursor = c;
        background = c;
        selection = "${c}3d";
      };
      statusRoles = {
        inherit (palette.semantic)
          error
          warning
          info
          success
          ;
        hint = palette.semantic.fgMuted;
        created = palette.semantic.success;
        modified = palette.semantic.warning;
        deleted = palette.semantic.error;
        conflict = palette.semantic.orange;
        renamed = palette.semantic.accent;
        predictive = palette.semantic.fgSubtle;
        unreachable = palette.semantic.fgSubtle;
        hidden = palette.semantic.fgSubtle;
        ignored = palette.semantic.fgSubtle;
      };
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
            "accents" = [
              s.accent
              s.secondary
              s.tertiary
            ];
            "background.appearance" = "opaque";
            "background" = s.bg;
            "surface.background" = s.surfaceContainerLow;
            "elevated_surface.background" = s.surfaceContainer;
            "editor.background" = s.bg;
            "editor.gutter.background" = s.bg;
            "editor.subheader.background" = s.surfaceContainer;
            "editor.foreground" = s.fg;
            "editor.active_line.background" = s.surfaceContainer;
            "editor.highlighted_line.background" = s.surfaceContainer;
            "editor.line_number" = s.fgSubtle;
            "editor.active_line_number" = s.fgBright;
            "editor.indent_guide" = s.borderSubtle;
            "editor.indent_guide_active" = s.border;
            "editor.wrap_guide" = s.borderSubtle;
            "editor.active_wrap_guide" = s.border;
            "editor.invisible" = s.fgSubtle;
            "editor.document_highlight.read_background" = "${s.accent}24";
            "editor.document_highlight.write_background" = "${s.warning}28";
            "editor.document_highlight.bracket_background" = "${s.accent}30";
            "search.match_background" = "${s.warning}38";
            "drop_target.background" = "${s.accent}30";
            "link_text.hover" = s.accent;
            "scrollbar.thumb.background" = "${s.fgSubtle}4c";
            "scrollbar.thumb.hover_background" = "${s.fgMuted}66";
            "scrollbar.thumb.border" = "#00000000";
            "scrollbar.track.background" = "#00000000";
            "scrollbar.track.border" = s.borderSubtle;
            "pane.focused_border" = s.border;
            "panel.background" = s.surfaceContainerLow;
            "panel.focused_border" = s.border;
            "panel.overlay_background" = s.surfaceContainer;
            "panel.overlay_hover" = s.hover;
            "panel.indent_guide" = s.borderSubtle;
            "panel.indent_guide_active" = s.border;
            "panel.indent_guide_hover" = s.fgSubtle;
            "status_bar.background" = s.surfaceContainerLow;
            "title_bar.background" = s.surfaceContainerLow;
            "title_bar.inactive_background" = s.surfaceContainerLow;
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
            "element.disabled" = s.surfaceContainerLow;
            "ghost_element.background" = "#00000000";
            "ghost_element.hover" = s.hover;
            "ghost_element.active" = s.selectionBg;
            "ghost_element.selected" = s.selectionBg;
            "ghost_element.disabled" = s.surfaceContainerLow;
            "text" = s.fg;
            "text.muted" = s.fgMuted;
            "text.placeholder" = s.fgSubtle;
            "text.disabled" = s.fgSubtle;
            "text.accent" = s.accent;
            "icon" = s.fg;
            "icon.muted" = s.fgMuted;
            "icon.disabled" = s.fgSubtle;
            "icon.placeholder" = s.fgSubtle;
            "icon.accent" = s.accent;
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
                inherit (s) cursor;
                background = s.accent;
                selection = "${s.selectionBg}cc";
              }
            ]
            ++ map mkPlayer [
              s.tertiary
              s.secondary
              s.success
              s.orange
              s.error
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
          }
          // lib.concatMapAttrs statusPair statusRoles;
        }
      ];
    };
}
