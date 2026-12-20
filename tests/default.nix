{
  lib,
  pkgs,
  kromaLib,
  spliceLib,
  self,
}:
let
  darkDiscord = kromaLib.mkPalette {
    scheme = kromaLib.palettes.dark-discord;
    name = "dark-discord";
  };

  lightScheme = {
    name = "Sample Light";
    polarity = "light";
    base00 = "fbf1c7";
    base01 = "ebdbb2";
    base02 = "d5c4a1";
    base03 = "bdae93";
    base04 = "665c54";
    base05 = "3c3836";
    base06 = "282828";
    base07 = "1d2021";
    base08 = "cc241d";
    base09 = "d65d0e";
    base0A = "f9e2af"; # bright yellow warning vs dark blue accent
    base0B = "98971a";
    base0C = "427b58";
    base0D = "076678"; # dark blue accent
    base0E = "8f3f71";
    base0F = "af3a03";
  };

  lightPalette = kromaLib.mkPalette { scheme = lightScheme; };

  fails = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;

  stubHjemBase = {
    options = {
      assertions = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      packages = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      xdg.config.files = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              source = lib.mkOption {
                type = lib.types.nullOr lib.types.path;
                default = null;
              };
              text = lib.mkOption {
                type = lib.types.nullOr lib.types.lines;
                default = null;
              };
              type = lib.mkOption {
                type = lib.types.str;
                default = "symlink";
              };
              permissions = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
              };
            };
          }
        );
        default = { };
      };
      xdg.data.files = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
        default = { };
      };
      files = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
        default = { };
      };
    };
  };

  stubRum = {
    options.rum = {
      misc.gtk = {
        enable = lib.mkEnableOption "gtk";
        packages = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
        settings = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
        };
        css = {
          gtk3 = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
          gtk4 = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
      };
      programs = {
        foot = {
          enable = lib.mkEnableOption "foot";
          settings = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
        };
        kitty = {
          enable = lib.mkEnableOption "kitty";
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        ghostty = {
          enable = lib.mkEnableOption "ghostty";
          themes = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        alacritty = {
          enable = lib.mkEnableOption "alacritty";
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        fuzzel = {
          enable = lib.mkEnableOption "fuzzel";
          settings = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
        };
        yazi = {
          enable = lib.mkEnableOption "yazi";
          theme = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        zed = {
          enable = lib.mkEnableOption "zed";
          themes = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        starship = {
          enable = lib.mkEnableOption "starship";
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
      };
    };
  };

  stubSplice = {
    options.splice.vars = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
    };
  };

  stubNixosBase = {
    options = {
      assertions = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      console.colors = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };
      environment = {
        etc = lib.mkOption {
          type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
          default = { };
        };
        systemPackages = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
      };
      fonts = {
        packages = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
        fontconfig.defaultFonts = lib.mkOption {
          type = lib.types.attrsOf (lib.types.listOf lib.types.str);
          default = { };
        };
      };
      programs.dconf.enable = lib.mkEnableOption "dconf";
      qt = {
        enable = lib.mkEnableOption "qt";
        platformTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
      };
      xdg.portal.enable = lib.mkEnableOption "xdg portal";
      services = {
        xserver.enable = lib.mkEnableOption "xserver";
        greetd.enable = lib.mkEnableOption "greetd";
        displayManager = {
          enable = lib.mkEnableOption "displayManager";
          noctalia-greeter = {
            enable = lib.mkEnableOption "noctalia-greeter";
            settings.appearance = lib.mkOption {
              type = lib.types.attrsOf lib.types.anything;
              default = { };
            };
          };
        };
      };
      hjem.extraModules = lib.mkOption {
        type = lib.types.listOf lib.types.deferredModule;
        default = [ ];
      };
      home-manager.sharedModules = lib.mkOption {
        type = lib.types.listOf lib.types.deferredModule;
        default = [ ];
      };
    };
  };

  stubHomeManager = {
    options = {
      assertions = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      home = {
        packages = lib.mkOption {
          type = lib.types.listOf lib.types.anything;
          default = [ ];
        };
        file = lib.mkOption {
          type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
          default = { };
        };
      };
      xdg = {
        configFile = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                source = lib.mkOption {
                  type = lib.types.nullOr lib.types.path;
                  default = null;
                };
                text = lib.mkOption {
                  type = lib.types.nullOr lib.types.lines;
                  default = null;
                };
              };
            }
          );
          default = { };
        };
        dataFile = lib.mkOption {
          type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
          default = { };
        };
      };
      programs = {
        foot = {
          enable = lib.mkEnableOption "foot";
          settings = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
        };
        ghostty = {
          enable = lib.mkEnableOption "ghostty";
          themes = lib.mkOption {
            type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
            default = { };
          };
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        starship = {
          enable = lib.mkEnableOption "starship";
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        yazi = {
          enable = lib.mkEnableOption "yazi";
          theme = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        zed-editor = {
          enable = lib.mkEnableOption "zed-editor";
          themes = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
          userSettings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
      };
    };
  };

  # Standalone Hjem without hjem-rum.
  hjemPlainEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
      self.hjemModules.default
      {
        kroma = {
          enable = true;
          name = "dark-discord";
          scheme = kromaLib.palettes.dark-discord;
          opacity.terminal = 1; # integer opacity must be accepted
          fonts.monospace.name = "JetBrainsMono Nerd Font";
          fonts.sizes.terminal = 13;
          targets.btop.enable = true;
          targets.noctalia.enable = true;
          targets.luciole.enable = true;
          targets.umbriel.enable = true;
          targets.herdr.enable = true;
          targets.micro.enable = true;
          templates.xdgConfigFiles."myapp/config.toml" = ./fixtures/custom.toml;
        };
      }
    ];
  };

  # Hjem with hjem-rum + nix-splice + partial overrides + light polarity test.
  hjemRumEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
      stubRum
      stubSplice
      self.hjemModules.default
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
        rum.programs.foot = {
          enable = true;
          settings.main.font = "CustomMono:size=14";
        };
        rum.programs.kitty.enable = true;
        rum.programs.ghostty = {
          enable = true;
          # Partial override must keep sibling ghostty theme keys.
          themes.dark-discord.background = "#000000";
        };
        rum.programs.alacritty.enable = true;
        rum.programs.fuzzel.enable = true;
        rum.programs.yazi = {
          enable = true;
          # Partial override must keep sibling yazi theme tables.
          theme.mgr.cwd.fg = "#ffffff";
        };
        rum.programs.zed.enable = true;
        rum.programs.starship.enable = true;
      }
    ];
  };

  # Light polarity Hjem evaluation (foot colors-light + initial-color-theme).
  hjemLightEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
      stubRum
      self.hjemModules.default
      {
        kroma = {
          enable = true;
          name = "sample-light";
          polarity = "light";
          scheme = lightScheme;
        };
        rum.programs.foot.enable = true;
      }
    ];
  };

  # Graphical NixOS host + end-to-end NixOS -> Hjem bridge evaluation.
  nixosGraphicalEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubNixosBase
      stubSplice
      self.nixosModules.default
      {
        xdg.portal.enable = true;
        services.displayManager.noctalia-greeter = {
          enable = true;
          # Partial override on greeter palette must keep sibling roles.
          settings.appearance.palette.primary = "#ff0000";
        };
        kroma = {
          enable = true;
          name = "dark-discord";
          scheme = kromaLib.palettes.dark-discord;
          semantic = {
            accent = "5197ed";
            border = "323238";
          };
          ansi.normal.red = "cb7676";
          fonts.monospace = {
            name = "JetBrainsMono Nerd Font";
            package = null;
          };
          templates.etc."kroma-test.toml" = ./fixtures/custom.toml;
        };
      }
    ];
  };

  # Feed the real forwarded `hjem.extraModules` into a Hjem eval with a partial per-user semantic override.
  bridgedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
      stubRum
      stubSplice
    ]
    ++ nixosGraphicalEval.config.hjem.extraModules
    ++ [
      {
        kroma.semantic.border = "abcdef";
      }
    ];
  };

  # End-to-end NixOS -> Home Manager bridge evaluation.
  bridgedHmEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHomeManager
      stubSplice
    ]
    ++ nixosGraphicalEval.config.home-manager.sharedModules
    ++ [
      {
        kroma = {
          semantic.border = "fedcba";
          targets = {
            luciole.enable = true;
            umbriel.enable = true;
            noctalia.manageConfig = true;
            btop.enable = true;
          };
          templates.xdgConfigFiles."hm-custom.toml" = ./fixtures/custom.toml;
        };
        programs.foot.enable = true;
        programs.ghostty.enable = true;
        programs.starship.enable = true;
        programs.yazi.enable = true;
        programs.zed-editor.enable = true;
      }
    ];
  };

  # Headless NixOS host (no portal/xserver/displayManager): gtk and qt must stay off.
  nixosHeadlessEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubNixosBase
      self.nixosModules.default
      {
        kroma = {
          enable = true;
          name = "dark-discord";
          scheme = kromaLib.palettes.dark-discord;
        };
      }
    ];
  };

  # Disabled kroma on NixOS must not inject hjem.extraModules.
  nixosDisabledEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubNixosBase
      self.nixosModules.default
      {
        kroma.enable = false;
      }
    ];
  };
in
lib.runTests {
  testColorHelpersAndLuminanceAccuracy = {
    expr = {
      norm = kromaLib.normalizeHex "#AbC";
      rgb = kromaLib.hexToRgb "#1a1a1e";
      hex = kromaLib.rgbToHex {
        r = 26;
        g = 26;
        b = 30;
      };
      mixed = kromaLib.mix "000000" "ffffff" 0.5;
      alpha = kromaLib.alphaToHex 1.0;
      onBlue = kromaLib.pickOnColor {
        bg = "5197ed";
        dark = "121214";
        light = "ffffff";
      };
      # Exact WCAG contrast on #7e7e7e is 5.17:1 (black) vs 4.06:1 (white): must pick black.
      onMidGray = kromaLib.pickOnColor {
        bg = "7e7e7e";
        dark = "000000";
        light = "ffffff";
      };
      invalidFails = fails (kromaLib.normalizeHex "zzzzzz");
    };
    expected = {
      norm = "aabbcc";
      rgb = {
        r = 26;
        g = 26;
        b = 30;
      };
      hex = "1a1a1e";
      mixed = "808080";
      alpha = "ff";
      onBlue = "121214";
      onMidGray = "000000";
      invalidFails = true;
    };
  };

  testFromBase16Yaml = {
    expr =
      let
        yamlScheme = kromaLib.fromBase16Yaml ./fixtures/sample-base16.yaml;
      in
      {
        inherit (yamlScheme) base00 base0D base0F;
      };
    expected = {
      base00 = "1a1a1e";
      base0D = "5197ed";
      base0F = "d9739f";
    };
  };

  testPalettePolarityContrastAndOverrides = {
    expr =
      let
        overridden = kromaLib.mkPalette {
          scheme = kromaLib.palettes.dark-discord;
          # Override accent to near-black; onAccent must recompute to light.
          semantic.accent = "18181b";
        };
        tokyo = kromaLib.mkPalette { scheme = kromaLib.palettes.tokyo-night; };
      in
      {
        lightPolarityAuto = lightPalette.polarity;
        # Light scheme has dark blue accent (needs light text) and bright yellow warning (needs dark text).
        lightOnAccent = lightPalette.semantic.onAccent;
        lightOnWarning = lightPalette.semantic.onWarning;
        recomputedOnAccent = overridden.semantic.onAccent;
        tokyoNormalMagenta = tokyo.ansi.normal.magenta;
        darkDiscordNormalMagenta = darkDiscord.ansi.normal.magenta;
      };
    expected = {
      lightPolarityAuto = "light";
      lightOnAccent = "fbf1c7";
      lightOnWarning = "1d2021";
      recomputedOnAccent = "ffffff";
      tokyoNormalMagenta = "bb9af7";
      darkDiscordNormalMagenta = "d9739f";
    };
  };

  testTemplatesAndZellijQuoting = {
    expr =
      let
        gtkCss = kromaLib.targets.mkGtkCss { palette = lightPalette; };
        zellij = kromaLib.targets.mkZellijTheme {
          palette = darkDiscord;
          name = "Dark Discord";
        };
        qtVarsLight = kromaLib.mkTemplateVars { palette = lightPalette; };
        lum = kromaLib.relativeLuminance;
      in
      {
        gtkHasOnWarning = lib.hasInfix "@define-color warning_fg_color #1d2021;" gtkCss;
        gtkHasOnAccent = lib.hasInfix "@define-color accent_fg_color #fbf1c7;" gtkCss;
        zellijQuoted = lib.hasInfix ''"Dark Discord" {'' zellij;
        # Qt light 3D bevels must satisfy Light > Midlight > Mid > Dark in luminance.
        qtLightBevelMonotonic =
          lum qtVarsLight.qtBevel.light > lum qtVarsLight.qtBevel.midlight
          && lum qtVarsLight.qtBevel.midlight > lum qtVarsLight.qtBevel.mid
          && lum qtVarsLight.qtBevel.mid > lum qtVarsLight.qtBevel.dark;
      };
    expected = {
      gtkHasOnWarning = true;
      gtkHasOnAccent = true;
      zellijQuoted = true;
      qtLightBevelMonotonic = true;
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
      surface = "#1a1a1e";
      surface_container = "#242428";
      hasTerminal = true;
      greeterSurfaceVariant = "#242428";
      greeterOutline = "#323238";
      greeterShadow = "#000000";
    };
  };

  testHjemPlainAndTemplates = {
    expr = {
      hasGtkCss = hjemPlainEval.config.xdg.config.files ? "gtk-3.0/gtk.css";
      hasGtk4Css = hjemPlainEval.config.xdg.config.files ? "gtk-4.0/gtk.css";
      hasQt5ct = hjemPlainEval.config.xdg.config.files ? "qt5ct/qt5ct.conf";
      hasQt6ct = hjemPlainEval.config.xdg.config.files ? "qt6ct/qt6ct.conf";
      hasNoctaliaPalette = hjemPlainEval.config.xdg.config.files ? "noctalia/palettes/dark-discord.json";
      hasNoctaliaConfig = hjemPlainEval.config.xdg.config.files ? "noctalia/config.toml";
      hasBtop = hjemPlainEval.config.xdg.config.files ? "btop/themes/dark-discord.theme";
      hasLuciole = hjemPlainEval.config.xdg.config.files ? "luciole/colors.toml";
      hasUmbriel = hjemPlainEval.config.xdg.config.files ? "umbriel/kroma.toml";
      hasKdeGlobals = hjemPlainEval.config.xdg.config.files ? "kdeglobals";
      hasKdeScheme = hjemPlainEval.config.xdg.data.files ? "color-schemes/dark-discord.colors";
      hasHerdr = hjemPlainEval.config.xdg.config.files ? "herdr-app/themes/dark-discord.json";
      herdrIsCopy =
        hjemPlainEval.config.xdg.config.files."herdr-app/themes/dark-discord.json".type == "copy";
      hasMicro = hjemPlainEval.config.xdg.config.files ? "micro/colorschemes/dark-discord.micro";
      customSplice = hjemPlainEval.config.xdg.config.files."myapp/config.toml".source.text;
    };
    expected = {
      hasGtkCss = true;
      hasGtk4Css = true;
      hasQt5ct = true;
      hasQt6ct = true;
      hasNoctaliaPalette = true;
      hasNoctaliaConfig = false;
      hasBtop = true;
      hasLuciole = true;
      hasUmbriel = true;
      hasKdeGlobals = true;
      hasKdeScheme = true;
      hasHerdr = true;
      herdrIsCopy = true;
      hasMicro = true;
      customSplice = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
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
      starshipPalette = hjemRumEval.config.rum.programs.starship.settings.palette;
      starshipBlue = hjemRumEval.config.rum.programs.starship.settings.palettes.dark_discord.blue;
      noctaliaConfigManaged = hjemRumEval.config.xdg.config.files ? "noctalia/config.toml";
      spliceAccent = hjemRumEval.config.splice.vars.kroma.semanticWithHash.accent;
    };
    expected = {
      rumGtkNotForced = true;
      directGtkWritten = true;
      footBg = "1a1a1e";
      footInitial = "dark";
      footFont = "CustomMono:size=14";
      footAlpha = 0.9;
      kittyBg = "#1a1a1e";
      ghosttyBgOverride = "#000000";
      ghosttySiblingKept = "#c8c7c7";
      alacrittyBg = "#1a1a1e";
      fuzzelBorder = "5197edff";
      yaziCwdOverride = "#ffffff";
      yaziHasTabs = true;
      yaziHasIndicator = true;
      yaziDroppedOldHovered = true;
      zedHasTheme = true;
      starshipPalette = "dark_discord";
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

  testNixosGraphicalHeadlessDisabledAndBridge = {
    expr = {
      consoleCount = builtins.length nixosGraphicalEval.config.console.colors;
      dconfGraphical = nixosGraphicalEval.config.programs.dconf.enable;
      qtGraphical = nixosGraphicalEval.config.qt.enable;
      greeterPrimaryOverride =
        nixosGraphicalEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.primary;
      greeterSiblingKept =
        nixosGraphicalEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.surface_variant;
      etcRendered = nixosGraphicalEval.config.environment.etc."kroma-test.toml".source.text;
      # End-to-end bridge: user override on `semantic.border` must keep NixOS `semantic.accent` and `ansi.normal.red`.
      bridgedBorder = bridgedHjemEval.config.kroma.palette.semantic.border;
      bridgedAccentKept = bridgedHjemEval.config.kroma.palette.semantic.accent;
      bridgedAnsiKept = bridgedHjemEval.config.kroma.palette.ansi.normal.red;
      bridgedThemePkgDeduped = bridgedHjemEval.config.kroma.targets.gtk.themePackage == null;
      # Headless host must not enable GTK/Qt.
      headlessGtkOff = !nixosHeadlessEval.config.kroma.targets.gtk.enable;
      headlessQtOff = !nixosHeadlessEval.config.kroma.targets.qt.enable;
      headlessDconfOff = !nixosHeadlessEval.config.programs.dconf.enable;
      # Disabled kroma must not inject hjem.extraModules.
      disabledBridgeEmpty = nixosDisabledEval.config.hjem.extraModules == [ ];
      disabledHmBridgeEmpty = nixosDisabledEval.config.home-manager.sharedModules == [ ];
    };
    expected = {
      consoleCount = 16;
      dconfGraphical = true;
      qtGraphical = true;
      greeterPrimaryOverride = "#ff0000";
      greeterSiblingKept = "#242428";
      etcRendered = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
      bridgedBorder = "abcdef";
      bridgedAccentKept = "5197ed";
      bridgedAnsiKept = "cb7676";
      bridgedThemePkgDeduped = true;
      headlessGtkOff = true;
      headlessQtOff = true;
      headlessDconfOff = true;
      disabledBridgeEmpty = true;
      disabledHmBridgeEmpty = true;
    };
  };

  testHomeManagerBridgeAndTargets = {
    expr = {
      border = bridgedHmEval.config.kroma.palette.semantic.border;
      accentKept = bridgedHmEval.config.kroma.palette.semantic.accent;
      hasGtk4 = bridgedHmEval.config.xdg.configFile ? "gtk-4.0/gtk.css";
      hasQt6 = bridgedHmEval.config.xdg.configFile ? "qt6ct/qt6ct.conf";
      hasKde = bridgedHmEval.config.xdg.dataFile ? "color-schemes/dark-discord.colors";
      hasLuciole = bridgedHmEval.config.xdg.configFile ? "luciole/colors.toml";
      hasUmbriel = bridgedHmEval.config.xdg.configFile ? "umbriel/kroma.toml";
      hasNoctaliaConfig = bridgedHmEval.config.xdg.configFile ? "noctalia/config.toml";
      hasBtop = bridgedHmEval.config.xdg.configFile ? "btop/themes/dark-discord.theme";
      footBg = bridgedHmEval.config.programs.foot.settings.colors-dark.background;
      ghosttyTheme = bridgedHmEval.config.programs.ghostty.settings.theme;
      starshipPalette = bridgedHmEval.config.programs.starship.settings.palette;
      yaziHasTabs = bridgedHmEval.config.programs.yazi.theme ? tabs;
      zedHasTheme = bridgedHmEval.config.programs.zed-editor.themes ? "dark-discord";
      spliceAccent = bridgedHmEval.config.splice.vars.kroma.semanticWithHash.accent;
      templateRendered = bridgedHmEval.config.xdg.configFile."hm-custom.toml".source.text;
    };
    expected = {
      border = "fedcba";
      accentKept = "5197ed";
      hasGtk4 = true;
      hasQt6 = true;
      hasKde = true;
      hasLuciole = true;
      hasUmbriel = true;
      hasNoctaliaConfig = true;
      hasBtop = true;
      footBg = "1a1a1e";
      ghosttyTheme = "dark-discord";
      starshipPalette = "dark_discord";
      yaziHasTabs = true;
      zedHasTheme = true;
      spliceAccent = "#5197ed";
      templateRendered = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
    };
  };
}
