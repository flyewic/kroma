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

  fails = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;

  stubHjemBase = {
    options = {
      packages = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
      };
      xdg.config.files = lib.mkOption {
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
      };
    };
  };

  stubSplice = {
    options.splice.vars = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
    };
  };

  # Evaluate Hjem without hjem-rum to ensure clean fallback and no missing-option errors.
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
          fonts.monospace.name = "JetBrainsMono Nerd Font";
          fonts.sizes.terminal = 13;
          templates.xdgConfigFiles."myapp/config.toml" = ./fixtures/custom.toml;
        };
      }
    ];
  };

  # Evaluate Hjem with hjem-rum + nix-splice stubs and user overrides.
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
          fonts = {
            monospace.name = "JetBrainsMono Nerd Font";
            sansSerif.name = "Inter";
            sizes.terminal = 13;
          };
          targets.noctalia.manageConfig = true;
        };
        rum.programs.foot = {
          enable = true;
          # User override must win over kroma's mkDefault.
          settings.main.font = "CustomMono:size=14";
        };
        rum.programs.ghostty.enable = true;
        rum.programs.fuzzel.enable = true;
        rum.programs.kitty.enable = false;
      }
    ];
  };

  # Evaluate NixOS module with stubs for NixOS options + hjem + noctalia-greeter.
  nixosEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      {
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
          services.displayManager.noctalia-greeter = {
            enable = lib.mkEnableOption "noctalia-greeter";
            settings.appearance = lib.mkOption {
              type = lib.types.attrsOf lib.types.anything;
              default = { };
            };
          };
          hjem.extraModules = lib.mkOption {
            type = lib.types.listOf lib.types.anything;
            default = [ ];
          };
        };
      }
      self.nixosModules.default
      {
        services.displayManager.noctalia-greeter.enable = true;
        kroma = {
          enable = true;
          name = "dark-discord";
          scheme = kromaLib.palettes.dark-discord;
          fonts.monospace = {
            name = "JetBrainsMono Nerd Font";
            package = null;
          };
          templates.etc."kroma-test.toml" = ./fixtures/custom.toml;
        };
      }
    ];
  };
in
lib.runTests {
  testColorHelpers = {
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

  testDarkDiscordElevation = {
    expr = {
      surface = darkDiscord.semantic.surface;
      surfaceContainer = darkDiscord.semantic.surfaceContainer;
      surfaceContainerLow = darkDiscord.semantic.surfaceContainerLow;
      border = darkDiscord.semantic.border;
    };
    expected = {
      surface = "1a1a1e";
      surfaceContainer = "242428";
      surfaceContainerLow = "121214";
      border = "323238";
    };
  };

  testNoctaliaFormat2Palette = {
    expr =
      let
        p = kromaLib.targets.mkNoctaliaPalette darkDiscord;
      in
      {
        inherit (p) version base;
        surface = p.dark.surface;
        surface_container = p.dark.surface_container;
        on_surface = p.dark.on_surface;
        hasTerminal = p.dark ? terminal && p.light ? terminal;
        termBg = p.dark.terminal.background;
      };
    expected = {
      version = 2;
      base = "dark-discord";
      surface = "#1a1a1e";
      surface_container = "#242428";
      on_surface = "#c8c7c7";
      hasTerminal = true;
      termBg = "#1a1a1e";
    };
  };

  testNoctaliaGreeterSchema = {
    expr =
      let
        p = kromaLib.targets.mkNoctaliaGreeterPalette darkDiscord;
      in
      {
        surface = p.surface;
        surface_variant = p.surface_variant;
        outline = p.outline;
        shadow = p.shadow;
      };
    expected = {
      surface = "#1a1a1e";
      surface_variant = "#242428";
      outline = "#323238";
      shadow = "#000000";
    };
  };

  testHjemWithoutRumFallback = {
    expr = {
      hasGtkCss = hjemPlainEval.config.xdg.config.files ? "gtk-3.0/gtk.css";
      hasGtk4Css = hjemPlainEval.config.xdg.config.files ? "gtk-4.0/gtk.css";
      hasQt5ct = hjemPlainEval.config.xdg.config.files ? "qt5ct/qt5ct.conf";
      hasQt6ct = hjemPlainEval.config.xdg.config.files ? "qt6ct/qt6ct.conf";
      hasNoctaliaPalette = hjemPlainEval.config.xdg.config.files ? "noctalia/palettes/dark-discord.json";
      hasNoctaliaConfig = hjemPlainEval.config.xdg.config.files ? "noctalia/config.toml";
      hasBtop = hjemPlainEval.config.xdg.config.files ? "btop/themes/dark-discord.theme";
      customSplice = hjemPlainEval.config.xdg.config.files."myapp/config.toml".text;
    };
    expected = {
      hasGtkCss = true;
      hasGtk4Css = true;
      hasQt5ct = true;
      hasQt6ct = true;
      hasNoctaliaPalette = true;
      hasNoctaliaConfig = false;
      hasBtop = true;
      customSplice = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
    };
  };

  testHjemWithRumAndSplice = {
    expr = {
      gtkEnabled = hjemRumEval.config.rum.misc.gtk.enable;
      gtkTheme = hjemRumEval.config.rum.misc.gtk.settings.theme-name;
      footBg = hjemRumEval.config.rum.programs.foot.settings.colors-dark.background;
      footFont = hjemRumEval.config.rum.programs.foot.settings.main.font;
      ghosttyTheme = hjemRumEval.config.rum.programs.ghostty.settings.theme;
      ghosttyHasPalette = hjemRumEval.config.rum.programs.ghostty.themes ? "dark-discord";
      fuzzelBorder = hjemRumEval.config.rum.programs.fuzzel.settings.colors.border;
      kittyUntouched = hjemRumEval.config.rum.programs.kitty.settings == { };
      noctaliaConfigManaged = hjemRumEval.config.xdg.config.files ? "noctalia/config.toml";
      spliceAccent = hjemRumEval.config.splice.vars.kroma.semanticWithHash.accent;
    };
    expected = {
      gtkEnabled = true;
      gtkTheme = "adw-gtk3-dark";
      footBg = "1a1a1e";
      footFont = "CustomMono:size=14";
      ghosttyTheme = "dark-discord";
      ghosttyHasPalette = true;
      fuzzelBorder = "5197edff";
      kittyUntouched = true;
      noctaliaConfigManaged = true;
      spliceAccent = "#5197ed";
    };
  };

  testNixosModuleEvaluation = {
    expr = {
      consoleCount = builtins.length nixosEval.config.console.colors;
      dconf = nixosEval.config.programs.dconf.enable;
      qtPlatform = nixosEval.config.qt.platformTheme;
      monoFont = nixosEval.config.fonts.fontconfig.defaultFonts.monospace;
      greeterScheme =
        nixosEval.config.services.displayManager.noctalia-greeter.settings.appearance.scheme;
      greeterSurfaceVariant =
        nixosEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.surface_variant;
      hjemBridgeCount = builtins.length nixosEval.config.hjem.extraModules;
      etcRendered = nixosEval.config.environment.etc."kroma-test.toml".text;
    };
    expected = {
      consoleCount = 16;
      dconf = true;
      qtPlatform = "qt5ct";
      monoFont = [ "JetBrainsMono Nerd Font" ];
      greeterScheme = "Synced";
      greeterSurfaceVariant = "#242428";
      hjemBridgeCount = 2;
      etcRendered = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
    };
  };
}
