{ lib }:
let
  mkLazygitTheme =
    palette:
    let
      s = palette.semanticWithHash;
    in
    {
      gui.theme = {
        activeBorderColor = [
          s.accent
          "bold"
        ];
        inactiveBorderColor = [ s.border ];
        searchingActiveBorderColor = [
          s.warning
          "bold"
        ];
        optionsTextColor = [ s.fgMuted ];
        selectedLineBgColor = [ s.selectionBg ];
        inactiveViewSelectedLineBgColor = [ s.surfaceContainer ];
        cherryPickedCommitFgColor = [ s.onTertiary ];
        cherryPickedCommitBgColor = [ s.tertiary ];
        markedBaseCommitFgColor = [ s.onAccent ];
        markedBaseCommitBgColor = [ s.accent ];
        unstagedChangesColor = [ s.error ];
        defaultFgColor = [ s.fg ];
      };
    };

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
      inherit (s) orange;
      red = s.error;
      purple = s.tertiary;
      rose = s.magenta;
      inherit (s) magenta;
      muted = s.fgMuted;
      subtle = s.fgSubtle;
      inherit (s) fg;
      inherit (s) bg;
      inherit (s) accent;
      surface = s.surfaceContainer;
      inherit (s) border;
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
in
{
  inherit
    mkLazygitTheme
    mkStarshipPalette
    mkFishColors
    mkFzfOpts
    ;
}
