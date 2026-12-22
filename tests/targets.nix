{
  lib,
  kromaLib,
  fixtures,
}:
let
  inherit (fixtures)
    darkDiscord
    lightPalette
    catppuccinLatte
    allPalettes
    ;
in
{
  testTemplatesContrastAndGenerators = {
    expr =
      let
        gtkCss = kromaLib.targets.mkGtkCss { palette = lightPalette; };
        zellij = kromaLib.targets.mkZellijTheme {
          palette = darkDiscord;
          name = "Dark Discord";
        };
        fish = kromaLib.targets.mkFishColors darkDiscord;
        fzfNord = kromaLib.targets.mkFzfOpts (kromaLib.mkPalette { scheme = kromaLib.palettes.nord; });
        fzfLatte = kromaLib.targets.mkFzfOpts catppuccinLatte;
        lum = kromaLib.relativeLuminance;
        cr = kromaLib.contrastRatio;

        # Every built-in + light palette must keep readable container contrast and selectionFg contrast.
        containersReadable = builtins.all (
          p:
          let
            c = (kromaLib.mkTemplateVars { palette = p; }).containers;
          in
          cr c.primaryContainer c.onPrimaryContainer >= 4.2
          && cr c.secondaryContainer c.onSecondaryContainer >= 4.2
          && cr c.tertiaryContainer c.onTertiaryContainer >= 4.2
          && cr c.errorContainer c.onErrorContainer >= 4.2
        ) allPalettes;

        selectionReadable = builtins.all (
          p: cr p.semantic.selectionBg p.semantic.selectionFg >= 4.5
        ) allPalettes;

        # KDE [Colors:Selection] BackgroundAlternate + ForegroundInactive must contrast against onAccent/accent.
        kdeSelectionReadable = builtins.all (
          p:
          let
            v = kromaLib.mkTemplateVars { palette = p; };
            parseRgb =
              csv:
              let
                parts = map lib.toInt (lib.splitString "," csv);
              in
              kromaLib.rgbToHex {
                r = builtins.elemAt parts 0;
                g = builtins.elemAt parts 1;
                b = builtins.elemAt parts 2;
              };
            bgAlt = parseRgb v.rgbCsv.selectionBgAlt;
            fgInactive = parseRgb v.rgbCsv.selectionFgInactive;
            fgNeg = parseRgb v.rgbCsv.selectionFgNegative;
          in
          cr bgAlt p.semantic.onAccent >= 3.0
          && cr p.semantic.accent fgInactive >= 3.0
          && cr p.semantic.accent fgNeg >= 4.0
        ) allPalettes;

        # Qt 3D bevels must satisfy Light > Midlight > Button > Mid > Dark on all dark & light schemes.
        qtBevelMonotonicAll = builtins.all (
          p:
          let
            b = (kromaLib.mkTemplateVars { palette = p; }).qtBevel;
            btn = p.semantic.surfaceContainer;
          in
          lum b.light >= lum b.midlight
          && lum b.midlight > lum btn
          && lum btn > lum b.mid
          && lum b.mid >= lum b.dark
        ) allPalettes;
      in
      {
        gtkHasOnWarning = lib.hasInfix "@define-color warning_fg_color #1d2021;" gtkCss;
        gtkHasOnAccent = lib.hasInfix "@define-color accent_fg_color #fbf1c7;" gtkCss;
        gtkRootUsesVar = lib.hasInfix "--headerbar-backdrop-color: var(--window-bg-color);" gtkCss;
        zellijQuoted = lib.hasInfix ''"Dark Discord" {'' zellij;
        zellijStructured =
          lib.hasInfix "ribbon_selected {" zellij && lib.hasInfix "multiplayer_user_colors {" zellij;
        btopAvailableFixed =
          let
            btop = kromaLib.targets.mkBtopTheme {
              palette = darkDiscord;
              opacity = 0.85;
            };
          in
          lib.hasInfix ''theme[main_bg]=""'' btop
          && lib.hasInfix ''theme[available_start]="#cb7676"'' btop
          && lib.hasInfix ''theme[available_end]="#4d9375"'' btop;
        zedHasPlayers =
          builtins.length
            (builtins.head (kromaLib.targets.mkZedTheme { palette = darkDiscord; }).themes).style.players >= 6;
        zedHighlightsDistinct = builtins.all (
          p:
          let
            inherit ((builtins.head (kromaLib.targets.mkZedTheme { palette = p; }).themes)) style;
            elevated = style."elevated_surface.background";
          in
          style."element.hover" != elevated
          && style."element.active" != elevated
          && style."element.selected" != elevated
          && style."ghost_element.hover" != elevated
          && style."ghost_element.active" != elevated
          && style."ghost_element.selected" != elevated
        ) allPalettes;
        zedStatusReadable =
          let
            roles = [
              "error"
              "warning"
              "info"
              "success"
              "hint"
              "created"
              "modified"
              "deleted"
              "conflict"
              "renamed"
              "predictive"
              "unreachable"
              "hidden"
              "ignored"
            ];
          in
          builtins.all (
            p:
            let
              inherit ((builtins.head (kromaLib.targets.mkZedTheme { palette = p; }).themes)) style;
            in
            builtins.all (
              r:
              style ? ${r}
              && style ? "${r}.background"
              && style ? "${r}.border"
              && cr style.text style."${r}.background" >= 4.5
            ) roles
          ) allPalettes;
        zedSyntaxComplete =
          let
            syn = (builtins.head (kromaLib.targets.mkZedTheme { palette = darkDiscord; }).themes).style.syntax;
          in
          syn.operator.color == "#5eaab5"
          && syn.attribute.color == "#5eaab5"
          && syn."string.escape".color == "#5eaab5"
          && syn."variable.special".color == "#cb7676"
          && syn."punctuation.special".color == "#d9739f"
          && syn.lifetime.color == "#cb7676";
        yaziHasIconAndFiletype =
          let
            y = kromaLib.targets.mkYaziTheme darkDiscord;
          in
          y ? icon && y ? filetype && y ? pick && y ? which && y.mgr ? count_selected;
        extraTemplatesRender =
          let
            oc = kromaLib.targets.mkOpencodeTheme darkDiscord;
            lg = kromaLib.targets.mkLazygitTheme darkDiscord;
            bat = kromaLib.targets.mkBatTheme {
              palette = darkDiscord;
              name = "Dark & <Discord>";
            };
            disc = kromaLib.targets.mkDiscordCss { palette = darkDiscord; };
            tg = kromaLib.targets.mkTelegramTheme { palette = darkDiscord; };
            st = kromaLib.targets.mkSteamCss darkDiscord;
            zc = kromaLib.targets.mkZenUserChrome { palette = darkDiscord; };
            zn = kromaLib.targets.mkZenUserContent { palette = darkDiscord; };
          in
          oc ? defs
          && oc.theme.background.dark == "bg"
          && cr oc.defs.fg oc.defs.diffAddedBg >= 4.5
          && cr oc.defs.fg oc.defs.diffRemovedBg >= 4.5
          && lg.gui.theme.defaultFgColor == [ "#c8c7c7" ]
          && lib.hasInfix "#141417" bat
          && lib.hasInfix "<string>Dark &amp; &lt;Discord&gt;</string>" bat
          && lib.hasInfix "--background-primary: #141417" disc
          && lib.hasInfix "windowBg: #141417" tg
          && lib.hasInfix "--adw-window-bg-rgb: 20,20,23" st
          && lib.hasInfix "--zen-primary-color" zc
          && lib.hasInfix "--in-content-page-background" zn;
        fishHasNormal = lib.hasInfix "set -g fish_color_normal c8c7c7" fish;
        fishHasSelection = lib.hasInfix "set -g fish_color_selection --background=${darkDiscord.semantic.selectionBg}" fish;
        fzfNordUsesLightOn = lib.hasInfix "fg+:#eceff4" fzfNord;
        fzfLatteUsesDarkOn = lib.hasInfix "fg+:#4c4f69" fzfLatte;
        inherit
          containersReadable
          selectionReadable
          kdeSelectionReadable
          qtBevelMonotonicAll
          ;
      };
    expected = {
      gtkHasOnWarning = true;
      gtkHasOnAccent = true;
      gtkRootUsesVar = true;
      zellijQuoted = true;
      zellijStructured = true;
      btopAvailableFixed = true;
      zedHasPlayers = true;
      zedHighlightsDistinct = true;
      zedStatusReadable = true;
      zedSyntaxComplete = true;
      yaziHasIconAndFiletype = true;
      extraTemplatesRender = true;
      fishHasNormal = true;
      fishHasSelection = true;
      fzfNordUsesLightOn = true;
      fzfLatteUsesDarkOn = true;
      containersReadable = true;
      selectionReadable = true;
      kdeSelectionReadable = true;
      qtBevelMonotonicAll = true;
    };
  };

  testNoctaliaAndGreeterSchemas = {
    expr =
      let
        p = kromaLib.targets.mkNoctaliaPalette darkDiscord;
        g = kromaLib.targets.mkNoctaliaGreeterPalette darkDiscord;
      in
      {
        inherit (p) version base;
        surface = p.dark.surface;
        surface_container = p.dark.surface_container;
        hasTerminal = p.dark ? terminal && p.light ? terminal;
        greeterSurfaceVariant = g.surface_variant;
        greeterOutline = g.outline;
        greeterShadow = g.shadow;
      };
    expected = {
      version = 2;
      base = "dark-discord";
      surface = "#141417";
      surface_container = "#1d1d21";
      hasTerminal = true;
      greeterSurfaceVariant = "#1d1d21";
      greeterOutline = "#2b2b31";
      greeterShadow = "#000000";
    };
  };
}
