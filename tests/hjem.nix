{
  lib,
  pkgs,
  kromaLib,
  stubs,
  fixtures,
}:
let
  # Standalone Hjem without hjem-rum.
  hjemPlainEval = fixtures.evalHjem [
    {
      kroma = {
        enable = true;
        name = "dark-discord";
        scheme = kromaLib.palettes.dark-discord;
        opacity.terminal = 1; # integer opacity must be accepted
        fonts.monospace.name = "JetBrainsMono Nerd Font";
        fonts.sizes.terminal = 13;
        targets = {
          btop.enable = true;
          noctalia.enable = true;
          luciole.enable = true;
          umbriel.enable = true;
          herdr.enable = true;
          micro.enable = true;
          opencode.enable = true;
          lazygit.enable = true;
          bat.enable = true;
          discord.enable = true;
          telegram.enable = true;
          steam.enable = true;
          zen.enable = true;
        };
        templates.xdgConfigFiles."myapp/config.toml" = ./fixtures/custom.toml;
      };
    }
  ];

  # Zen with explicit profileDir installs under $HOME (`files`) instead of `xdg.config.files`.
  hjemZenProfileEval = fixtures.evalHjem [
    {
      kroma = {
        enable = true;
        name = "dark-discord";
        scheme = kromaLib.palettes.dark-discord;
        targets.zen = {
          enable = true;
          profileDir = ".zen/default";
        };
      };
    }
  ];

  # Hjem with hjem-rum + nix-splice + partial overrides.
  hjemRumEval = fixtures.evalHjem [
    stubs.stubRum
    stubs.stubSplice
    {
      kroma = {
        enable = true;
        name = "dark-discord";
        scheme = kromaLib.palettes.dark-discord;
        opacity = {
          terminal = 0.9;
          popups = 0.95;
        };
        fonts = {
          monospace.name = "JetBrainsMono Nerd Font";
          sansSerif.name = "Inter";
          sizes.terminal = 13;
        };
        targets.noctalia.manageConfig = true;
      };
      rum.programs = {
        foot = {
          enable = true;
          settings.main.font = "CustomMono:size=14";
        };
        kitty.enable = true;
        ghostty = {
          enable = true;
          # Partial override must keep sibling ghostty theme keys.
          themes.dark-discord.background = "#000000";
        };
        alacritty.enable = true;
        fuzzel.enable = true;
        yazi = {
          enable = true;
          # Partial override must keep sibling yazi theme tables.
          theme.mgr.cwd.fg = "#ffffff";
        };
        zed.enable = true;
        starship.enable = true;
      };
    }
  ];

  # Light polarity Hjem evaluation: polarity auto-detected from scheme.polarity without explicit kroma.polarity.
  hjemLightEval = fixtures.evalHjem [
    stubs.stubRum
    {
      kroma = {
        enable = true;
        name = "sample-light";
        scheme = fixtures.lightScheme;
      };
      rum.programs.foot.enable = true;
    }
  ];

  # Disabled Hjem evaluation must evaluate cleanly with strict file submodules (no empty kde data file).
  hjemDisabledEval = fixtures.evalHjem [
    {
      kroma.enable = false;
    }
  ];

  # Headless NixOS host bridged into Hjem (qt/kde disabled).
  headlessBridgedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [ stubs.stubHjemBase ] ++ fixtures.nixosHeadlessEval.config.hjem.extraModules;
  };
in
{
  testHjemPlainAndTemplates = {
    expr =
      let
        cfgFiles = hjemPlainEval.config.xdg.config.files;
        dataFiles = hjemPlainEval.config.xdg.data.files;
      in
      {
        gtkCssRendered =
          lib.hasInfix "@define-color accent_bg_color #5197ed;"
            cfgFiles."gtk-3.0/gtk.css".source.text;
        gtk4IsCopy = cfgFiles."gtk-4.0/gtk.css".type == "copy";
        qt5ctRendered = lib.hasInfix "custom_palette=true" cfgFiles."qt5ct/qt5ct.conf".source.text;
        # Qt general UI font must NOT fall back to monospace when sansSerif.name is null.
        qtNoMonoGeneralFont = !(lib.hasInfix "general=" cfgFiles."qt5ct/qt5ct.conf".source.text);
        qt6ctColorsRendered =
          lib.hasInfix "[ColorScheme]"
            cfgFiles."qt6ct/colors/dark-discord.conf".source.text;
        hasNoctaliaPalette = cfgFiles ? "noctalia/palettes/dark-discord.json";
        hasNoctaliaConfig = cfgFiles ? "noctalia/config.toml";
        btopRendered =
          lib.hasInfix ''theme[selected_fg]="#ffffff"''
            cfgFiles."btop/themes/dark-discord.theme".source.text;
        hasLuciole = cfgFiles ? "luciole/colors.toml";
        lucioleRendered =
          (kromaLib.targets.mkLuciolePalette fixtures.darkDiscord).colors.primary == "#5197ed";
        umbrielRendered = lib.hasInfix ''focused = "#5197edFF"'' cfgFiles."umbriel/kroma.toml".source.text;
        kdeGlobalsRendered =
          lib.hasInfix "[UiSettings]" cfgFiles."kdeglobals".source.text
          && lib.hasInfix "ColorScheme=dark-discord" cfgFiles."kdeglobals".source.text;
        kdeGlobalsIsCopy = cfgFiles."kdeglobals".type == "copy";
        kdeSchemeRendered =
          lib.hasInfix "[Colors:Selection]"
            dataFiles."color-schemes/dark-discord.colors".source.text;
        hasHerdr = cfgFiles ? "herdr-app/themes/dark-discord.json";
        herdrIsCopy = cfgFiles."herdr-app/themes/dark-discord.json".type == "copy";
        microRendered =
          lib.hasInfix ''color-link default "#c8c7c7,#141417"''
            cfgFiles."micro/colorschemes/dark-discord.micro".source.text;
        hasOpencode = cfgFiles ? "opencode/themes/dark-discord.json";
        hasLazygit = cfgFiles ? "lazygit/config.yml";
        batRendered = lib.hasInfix "#141417" cfgFiles."bat/themes/dark-discord.tmTheme".source.text;
        discordRendered =
          lib.hasInfix "--background-primary: #141417"
            cfgFiles."goofcord/themes/dark-discord.css".source.text;
        telegramRendered =
          lib.hasInfix "windowBg: #141417"
            cfgFiles."telegram/themes/dark-discord.tdesktop-theme".source.text;
        steamRendered = lib.hasInfix "--adw-window-bg-rgb: 20,20,23" cfgFiles."kroma/steam.css".source.text;
        zenDefaultXdg = cfgFiles ? "kroma/zen/userChrome.css" && cfgFiles ? "kroma/zen/userContent.css";
        zenProfileHome =
          hjemZenProfileEval.config.files ? ".zen/default/chrome/userChrome.css"
          && hjemZenProfileEval.config.files ? ".zen/default/chrome/userContent.css"
          && !(hjemZenProfileEval.config.xdg.config.files ? "kroma/zen/userChrome.css");
        customSplice = cfgFiles."myapp/config.toml".source.text;
        disabledHjemClean =
          hjemDisabledEval.config.xdg.data.files == { } && hjemDisabledEval.config.xdg.config.files == { };
        headlessBridgedKdeClean =
          headlessBridgedHjemEval.config.xdg.data.files == { }
          && !(headlessBridgedHjemEval.config.xdg.config.files ? "kdeglobals");
      };
    expected = {
      gtkCssRendered = true;
      gtk4IsCopy = true;
      qt5ctRendered = true;
      qtNoMonoGeneralFont = true;
      qt6ctColorsRendered = true;
      hasNoctaliaPalette = true;
      hasNoctaliaConfig = false;
      btopRendered = true;
      hasLuciole = true;
      lucioleRendered = true;
      umbrielRendered = true;
      kdeGlobalsRendered = true;
      kdeGlobalsIsCopy = true;
      kdeSchemeRendered = true;
      hasHerdr = true;
      herdrIsCopy = true;
      microRendered = true;
      hasOpencode = true;
      hasLazygit = true;
      batRendered = true;
      discordRendered = true;
      telegramRendered = true;
      steamRendered = true;
      zenDefaultXdg = true;
      zenProfileHome = true;
      customSplice = fixtures.expectedCustomToml;
      disabledHjemClean = true;
      headlessBridgedKdeClean = true;
    };
  };

  testHjemWithRumTargetsAndPartialOverrides = {
    expr = {
      # GTK does NOT auto-enable rum.misc.gtk (avoids GTK_THEME overriding libadwaita).
      rumGtkNotForced = !hjemRumEval.config.rum.misc.gtk.enable;
      directGtkWritten = hjemRumEval.config.xdg.config.files ? "gtk-4.0/gtk.css";
      footBg = hjemRumEval.config.rum.programs.foot.settings.colors-dark.background;
      footInitial = hjemRumEval.config.rum.programs.foot.settings.main.initial-color-theme;
      footFont = hjemRumEval.config.rum.programs.foot.settings.main.font;
      footAlpha = hjemRumEval.config.rum.programs.foot.settings.colors-dark.alpha;
      kittyBg = hjemRumEval.config.rum.programs.kitty.settings.background;
      ghosttyBgOverride = hjemRumEval.config.rum.programs.ghostty.themes.dark-discord.background;
      ghosttySiblingKept = hjemRumEval.config.rum.programs.ghostty.themes.dark-discord.foreground;
      alacrittyBg = hjemRumEval.config.rum.programs.alacritty.settings.colors.primary.background;
      fuzzelBorder = hjemRumEval.config.rum.programs.fuzzel.settings.colors.border;
      # Yazi partial override keeps sibling tables and uses Yazi 26+ tabs/indicator keys.
      yaziCwdOverride = hjemRumEval.config.rum.programs.yazi.theme.mgr.cwd.fg;
      yaziHasTabs = hjemRumEval.config.rum.programs.yazi.theme ? tabs;
      yaziHasIndicator = hjemRumEval.config.rum.programs.yazi.theme ? indicator;
      yaziDroppedOldHovered = !(hjemRumEval.config.rum.programs.yazi.theme.mgr ? hovered);
      zedHasTheme = hjemRumEval.config.rum.programs.zed.themes ? "dark-discord";
      # Zed font sizes converted from pt (13pt/11pt) to px (17px/15px).
      zedBufferFontPx = hjemRumEval.config.rum.programs.zed.settings.buffer_font_size;
      zedUiFontPx = hjemRumEval.config.rum.programs.zed.settings.ui_font_size;
      starshipPalette = hjemRumEval.config.rum.programs.starship.settings.palette;
      starshipBlue = hjemRumEval.config.rum.programs.starship.settings.palettes."dark-discord".blue;
      noctaliaConfigManaged = hjemRumEval.config.xdg.config.files ? "noctalia/config.toml";
      spliceAccent = hjemRumEval.config.splice.vars.kroma.semanticWithHash.accent;
    };
    expected = {
      rumGtkNotForced = true;
      directGtkWritten = true;
      footBg = "141417";
      footInitial = "dark";
      footFont = "CustomMono:size=14";
      footAlpha = 0.9;
      kittyBg = "#141417";
      ghosttyBgOverride = "#000000";
      ghosttySiblingKept = "#c8c7c7";
      alacrittyBg = "#141417";
      fuzzelBorder = "5197edff";
      yaziCwdOverride = "#ffffff";
      yaziHasTabs = true;
      yaziHasIndicator = true;
      yaziDroppedOldHovered = true;
      zedHasTheme = true;
      zedBufferFontPx = 17;
      zedUiFontPx = 15;
      starshipPalette = "dark-discord";
      starshipBlue = "#5197ed";
      noctaliaConfigManaged = true;
      spliceAccent = "#5197ed";
    };
  };

  testLightPolarityFootAndGtk = {
    expr = {
      footInitial = hjemLightEval.config.rum.programs.foot.settings.main.initial-color-theme;
      footLightBg = hjemLightEval.config.rum.programs.foot.settings.colors-light.background;
      gtkSettings = hjemLightEval.config.xdg.config.files."gtk-3.0/settings.ini".source.text;
    };
    expected = {
      footInitial = "light";
      footLightBg = "fbf1c7";
      gtkSettings = ''
        [Settings]
        gtk-application-prefer-dark-theme=false
        gtk-theme-name=adw-gtk3
      '';
    };
  };
}
