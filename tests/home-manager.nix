{
  lib,
  pkgs,
  kromaLib,
  stubs,
  fixtures,
}:
let
  # End-to-end NixOS -> Home Manager bridge evaluation.
  bridgedHmEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubs.stubHomeManager
      stubs.stubSplice
    ]
    ++ fixtures.nixosGraphicalEval.config.home-manager.sharedModules
    ++ [
      {
        kroma = {
          semantic.border = "fedcba";
          targets = {
            kde.enable = true;
            luciole.enable = true;
            umbriel.enable = true;
            noctalia.manageConfig = true;
            btop.enable = true;
            herdr.enable = true;
            micro.enable = true;
            opencode.enable = true;
            lazygit.enable = true;
            bat.enable = true;
            discord.enable = true;
            telegram.enable = true;
            steam.enable = true;
            zen = {
              enable = true;
              profileDir = ".zen/default";
            };
          };
          templates.xdgConfigFiles."hm-custom.toml" = ./fixtures/custom.toml;
        };
        # Override a kroma-managed file via `.text` (derives `.source` at mkDefault 1000) to verify no collision.
        xdg.configFile."btop/themes/dark-discord.theme".text = "# user btop override\n";
        programs = {
          foot.enable = true;
          kitty = {
            enable = true;
            font = {
              name = "UserKittyFont";
              size = 15;
            };
          };
          ghostty.enable = true;
          alacritty.enable = true;
          fuzzel.enable = true;
          starship.enable = true;
          yazi.enable = true;
          zed-editor.enable = true;
          btop.enable = true;
          micro.enable = true;
        };
      }
    ];
  };

  # Standalone Home Manager with HM `gtk.enable = true`, `qt.qt6ctSettings`, and light polarity auto-detection.
  hmStandaloneGtkQtEval = fixtures.evalHm [
    {
      kroma = {
        enable = true;
        name = "sample-light";
        scheme = fixtures.lightScheme;
        targets.gtk.enable = true;
        targets.qt.enable = true;
      };
      gtk.enable = true;
      qt = {
        enable = true;
        qt6ctSettings.Appearance.custom_option = "keep";
      };
    }
  ];

  # Standalone HM auto-enable test (checks Linux vs Darwin platform gating for gtk/qt/kde).
  hmAutoPlatformEval = fixtures.evalHm [
    {
      kroma = {
        enable = true;
        name = "dark-discord";
        scheme = kromaLib.palettes.dark-discord;
      };
    }
  ];

  # Disabled Home Manager evaluation must evaluate cleanly with strict file submodules (no empty kde dataFile).
  hmDisabledEval = fixtures.evalHm [
    {
      kroma.enable = false;
    }
  ];
in
{
  testHomeManagerBridgeAndTargets = {
    expr =
      let
        cfgFiles = bridgedHmEval.config.xdg.configFile;
      in
      {
        border = bridgedHmEval.config.kroma.palette.semantic.border;
        accentKept = bridgedHmEval.config.kroma.palette.semantic.accent;
        gtk4Rendered =
          lib.hasInfix "@define-color accent_bg_color #5197ed;"
            cfgFiles."gtk-4.0/gtk.css".source.text;
        qt6Rendered = lib.hasInfix "custom_palette=true" cfgFiles."qt6ct/qt6ct.conf".source.text;
        kdeSchemeRendered =
          lib.hasInfix "ColorScheme=dark-discord"
            bridgedHmEval.config.xdg.dataFile."color-schemes/dark-discord.colors".source.text;
        kdeGlobalsCopiedViaActivation = bridgedHmEval.config.home.activation ? kromaKdeglobals;
        herdrCopiedViaActivation = bridgedHmEval.config.home.activation ? kromaHerdrTheme;
        herdrNotSymlinked = !(cfgFiles ? "herdr-app/themes/dark-discord.json");
        hasLuciole = cfgFiles ? "luciole/colors.toml";
        umbrielRendered = lib.hasInfix ''focused = "#5197edFF"'' cfgFiles."umbriel/kroma.toml".source.text;
        microRendered =
          lib.hasInfix "color-link default"
            cfgFiles."micro/colorschemes/dark-discord.micro".source.text;
        hasNoctaliaConfig = cfgFiles ? "noctalia/config.toml";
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
        zenHomeFiles =
          bridgedHmEval.config.home.file ? ".zen/default/chrome/userChrome.css"
          && bridgedHmEval.config.home.file ? ".zen/default/chrome/userContent.css";
        # User `.text` override on a kroma-managed HM file must win without mkDefault collision.
        btopTextOverrideWon =
          cfgFiles."btop/themes/dark-discord.theme".source.text == "# user btop override\n";
        footBg = bridgedHmEval.config.programs.foot.settings.colors-dark.background;
        # Kitty explicit `programs.kitty.font` must not be shadowed by `settings.font_family`/`font_size`.
        kittyBg = bridgedHmEval.config.programs.kitty.settings.background;
        kittyFontNotShadowed =
          !(bridgedHmEval.config.programs.kitty.settings ? font_family)
          && !(bridgedHmEval.config.programs.kitty.settings ? font_size);
        ghosttyTheme = bridgedHmEval.config.programs.ghostty.settings.theme;
        alacrittyBg = bridgedHmEval.config.programs.alacritty.settings.colors.primary.background;
        fuzzelBorder = bridgedHmEval.config.programs.fuzzel.settings.colors.border;
        starshipPalette = bridgedHmEval.config.programs.starship.settings.palette;
        yaziHasTabs = bridgedHmEval.config.programs.yazi.theme ? tabs;
        zedHasTheme = bridgedHmEval.config.programs.zed-editor.themes ? "dark-discord";
        hmBtopSelected = bridgedHmEval.config.programs.btop.settings.color_theme;
        hmMicroSelected = bridgedHmEval.config.programs.micro.settings.colorscheme;
        hmDconfDark = bridgedHmEval.config.dconf.settings."org/gnome/desktop/interface".color-scheme;
        spliceAccent = bridgedHmEval.config.splice.vars.kroma.semanticWithHash.accent;
        templateRendered = cfgFiles."hm-custom.toml".source.text;
        # Standalone HM platform gating: gtk/qt/kde only auto-enable on Linux.
        hmPlatformGateMatchesOs =
          hmAutoPlatformEval.config.kroma.targets.gtk.enable == pkgs.stdenv.hostPlatform.isLinux
          && hmAutoPlatformEval.config.kroma.targets.qt.enable == pkgs.stdenv.hostPlatform.isLinux
          && hmAutoPlatformEval.config.kroma.targets.kde.enable == pkgs.stdenv.hostPlatform.isLinux;
        # Standalone HM with gtk.enable = true + qt.qt6ctSettings + auto light polarity.
        hmAutoLightPolarity = hmStandaloneGtkQtEval.config.kroma.polarity;
        hmGtk3Merged = hmStandaloneGtkQtEval.config.gtk.gtk3.extraConfig.gtk-theme-name == "adw-gtk3";
        hmGtk4NoXdgCollision = !(hmStandaloneGtkQtEval.config.xdg.configFile ? "gtk-4.0/settings.ini");
        hmQt6Merged =
          hmStandaloneGtkQtEval.config.qt.qt6ctSettings.Appearance.custom_option == "keep"
          && hmStandaloneGtkQtEval.config.qt.qt6ctSettings.Appearance.custom_palette == true;
        hmQt6NoXdgCollision = !(hmStandaloneGtkQtEval.config.xdg.configFile ? "qt6ct/qt6ct.conf");
        hmDisabledClean =
          hmDisabledEval.config.xdg.dataFile == { } && hmDisabledEval.config.xdg.configFile == { };
      };
    expected = {
      border = "fedcba";
      accentKept = "5197ed";
      gtk4Rendered = true;
      qt6Rendered = true;
      kdeSchemeRendered = true;
      kdeGlobalsCopiedViaActivation = true;
      herdrCopiedViaActivation = true;
      herdrNotSymlinked = true;
      hasLuciole = true;
      umbrielRendered = true;
      microRendered = true;
      hasNoctaliaConfig = true;
      hasOpencode = true;
      hasLazygit = true;
      batRendered = true;
      discordRendered = true;
      telegramRendered = true;
      steamRendered = true;
      zenHomeFiles = true;
      btopTextOverrideWon = true;
      footBg = "141417";
      kittyBg = "#141417";
      kittyFontNotShadowed = true;
      ghosttyTheme = "dark-discord";
      alacrittyBg = "#141417";
      fuzzelBorder = "5197edff";
      starshipPalette = "dark-discord";
      yaziHasTabs = true;
      zedHasTheme = true;
      hmBtopSelected = "dark-discord";
      hmMicroSelected = "dark-discord";
      hmDconfDark = "prefer-dark";
      spliceAccent = "#5197ed";
      templateRendered = fixtures.expectedCustomToml;
      hmPlatformGateMatchesOs = true;
      hmAutoLightPolarity = "light";
      hmGtk3Merged = true;
      hmGtk4NoXdgCollision = true;
      hmQt6Merged = true;
      hmQt6NoXdgCollision = true;
      hmDisabledClean = true;
    };
  };
}
