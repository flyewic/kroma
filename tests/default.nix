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

  catppuccinLatteScheme = {
    name = "Catppuccin Latte";
    polarity = "light";
    base00 = "eff1f5";
    base01 = "e6e9ef";
    base02 = "ccd0da";
    base03 = "bcc0cc";
    base04 = "acb0be";
    base05 = "4c4f69";
    base06 = "dc8a78"; # non-monotonic rosewater
    base07 = "7287fd"; # non-monotonic lavender
    base08 = "d20f39";
    base09 = "fe640b";
    base0A = "df8e1d";
    base0B = "40a02b";
    base0C = "179299";
    base0D = "1e66f5";
    base0E = "8839ef";
    base0F = "dd7878";
  };

  lightPalette = kromaLib.mkPalette { scheme = lightScheme; };
  catppuccinLatte = kromaLib.mkPalette { scheme = catppuccinLatteScheme; };

  # Strict Hjem file submodule matching real feel-co/hjem: `source` is required when `text` is null.
  hjemFileSubmodule = lib.types.submodule (
    { config, ... }:
    {
      options = {
        source = lib.mkOption {
          type = lib.types.path;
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
      config = lib.mkIf (config.text != null) {
        source = lib.mkDefault (pkgs.writeText "hjem-text" config.text);
      };
    }
  );

  # Strict Home Manager file submodule matching upstream `modules/lib/file-type.nix`:
  # `source` has no default and `.text` derives `.source = lib.mkDefault ...` (priority 1000).
  hmFileSubmodule = lib.types.submodule (
    { config, ... }:
    {
      options = {
        source = lib.mkOption {
          type = lib.types.path;
        };
        text = lib.mkOption {
          type = lib.types.nullOr lib.types.lines;
          default = null;
        };
      };
      config = lib.mkIf (config.text != null) {
        source = lib.mkDefault (pkgs.writeText "hm-text" config.text);
      };
    }
  );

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
        type = lib.types.attrsOf hjemFileSubmodule;
        default = { };
      };
      xdg.data.files = lib.mkOption {
        type = lib.types.attrsOf hjemFileSubmodule;
        default = { };
      };
      files = lib.mkOption {
        type = lib.types.attrsOf hjemFileSubmodule;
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
        sessionVariables = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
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
      programs.dconf = {
        enable = lib.mkEnableOption "dconf";
        profiles = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options.databases = lib.mkOption {
                type = lib.types.listOf lib.types.anything;
                default = [ ];
              };
            }
          );
          default = { };
        };
      };
      qt = {
        enable = lib.mkEnableOption "qt";
        platformTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
      };
      xdg.portal.enable = lib.mkEnableOption "xdg portal";
      boot.loader.limine = {
        enable = lib.mkEnableOption "limine";
        style = {
          backdrop = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };
          interface = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
          graphicalTerminal = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
      };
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
        activation = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
        };
        file = lib.mkOption {
          type = lib.types.attrsOf hmFileSubmodule;
          default = { };
        };
      };
      xdg = {
        configHome = lib.mkOption {
          type = lib.types.str;
          default = "/home/test/.config";
        };
        configFile = lib.mkOption {
          type = lib.types.attrsOf hmFileSubmodule;
          default = { };
        };
        dataFile = lib.mkOption {
          type = lib.types.attrsOf hmFileSubmodule;
          default = { };
        };
      };
      gtk = {
        enable = lib.mkEnableOption "gtk";
        theme = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        colorScheme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
        font = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        iconTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        cursorTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        gtk3 = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          theme = lib.mkOption {
            type = lib.types.nullOr lib.types.anything;
            default = null;
          };
          extraConfig = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
          extraCss = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
        gtk4 = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          extraConfig = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
          extraCss = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
      };
      qt = {
        enable = lib.mkEnableOption "qt";
        qt5ctSettings = lib.mkOption {
          type = lib.types.nullOr (lib.types.attrsOf (lib.types.attrsOf lib.types.anything));
          default = null;
        };
        qt6ctSettings = lib.mkOption {
          type = lib.types.nullOr (lib.types.attrsOf (lib.types.attrsOf lib.types.anything));
          default = null;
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
          font = lib.mkOption {
            type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
            default = null;
          };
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
        btop = {
          enable = lib.mkEnableOption "btop";
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
        micro = {
          enable = lib.mkEnableOption "micro";
          settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = { };
          };
        };
      };
      dconf.settings = lib.mkOption {
        type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
        default = { };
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

  # Light polarity Hjem evaluation: polarity auto-detected from scheme.polarity without explicit kroma.polarity.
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
          scheme = lightScheme;
        };
        rum.programs.foot.enable = true;
      }
    ];
  };

  # Disabled Hjem evaluation must evaluate cleanly with strict file submodules (no empty kde data file).
  hjemDisabledEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
      self.hjemModules.default
      {
        kroma.enable = false;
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
        boot.loader.limine = {
          enable = true;
          style.interface.brandingColor = "ff0000";
        };
        kroma = {
          enable = true;
          name = "dark-discord";
          targets.limine.transparency = "50";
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
          cursor.name = "Bibata-Modern-Classic";
          templates.etc."kroma-test.toml" = ./fixtures/custom.toml;
        };
        # Normal-priority fallback font must append AFTER kroma's font (mkOrder 600).
        fonts.fontconfig.defaultFonts.monospace = [ "Symbols Nerd Font" ];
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

  # Per-user scheme override in bridged Hjem must auto-detect light polarity and NOT inherit NixOS dark semantic overrides.
  bridgedHjemSchemeOverrideEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
    ]
    ++ nixosGraphicalEval.config.hjem.extraModules
    ++ [
      {
        kroma.scheme = lightScheme;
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
            kde.enable = true;
            luciole.enable = true;
            umbriel.enable = true;
            noctalia.manageConfig = true;
            btop.enable = true;
            herdr.enable = true;
            micro.enable = true;
          };
          templates.xdgConfigFiles."hm-custom.toml" = ./fixtures/custom.toml;
        };
        # Override a kroma-managed file via `.text` (derives `.source` at mkDefault 1000) to verify no collision.
        xdg.configFile."btop/themes/dark-discord.theme".text = "# user btop override\n";
        programs.foot.enable = true;
        programs.kitty = {
          enable = true;
          font = {
            name = "UserKittyFont";
            size = 15;
          };
        };
        programs.ghostty.enable = true;
        programs.alacritty.enable = true;
        programs.fuzzel.enable = true;
        programs.starship.enable = true;
        programs.yazi.enable = true;
        programs.zed-editor.enable = true;
        programs.btop.enable = true;
        programs.micro.enable = true;
      }
    ];
  };

  # Standalone Home Manager with HM `gtk.enable = true`, `qt.qt6ctSettings`, and light polarity auto-detection.
  hmStandaloneGtkQtEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHomeManager
      self.homeManagerModules.default
      {
        kroma = {
          enable = true;
          name = "sample-light";
          scheme = lightScheme;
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
  };

  # Standalone HM auto-enable test (checks Linux vs Darwin platform gating for gtk/qt/kde).
  hmAutoPlatformEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHomeManager
      self.homeManagerModules.default
      {
        kroma = {
          enable = true;
          name = "dark-discord";
          scheme = kromaLib.palettes.dark-discord;
        };
      }
    ];
  };

  # Disabled Home Manager evaluation must evaluate cleanly with strict file submodules (no empty kde dataFile).
  hmDisabledEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHomeManager
      self.homeManagerModules.default
      {
        kroma.enable = false;
      }
    ];
  };

  # Headless NixOS host bridged into Hjem + HM (qt/kde disabled).
  headlessBridgedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
    ]
    ++ nixosHeadlessEval.config.hjem.extraModules;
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

  # Disabled kroma on NixOS still exposes kroma options to Hjem/HM cleanly with enable = false.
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

  disabledBridgedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubHjemBase
    ]
    ++ nixosDisabledEval.config.hjem.extraModules
    ++ [
      {
        kroma.targets.btop.enable = true;
      }
    ];
  };

  nixosNoIntegrationEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubNixosBase
      self.nixosModules.default
      {
        kroma = {
          enable = true;
          scheme = kromaLib.palettes.dark-discord;
          hjemIntegration.enable = false;
          homeManagerIntegration.enable = false;
        };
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
        lightYamlDrv = pkgs.writeText "light-test.yaml" ''
          name: "Test Light YAML"
          variant: "light"
        '';
        yamlPalette = kromaLib.mkPalette { scheme = ./fixtures/sample-base16.yaml; };
      in
      {
        inherit (yamlScheme) base00 base0D base0F;
        yamlNameParsed = yamlPalette.name;
        drvRecognizedAsYaml = kromaLib.isYamlPath lightYamlDrv;
      };
    expected = {
      base00 = "1a1a1e";
      base0D = "5197ed";
      base0F = "d9739f";
      yamlNameParsed = "Sample Dark";
      drvRecognizedAsYaml = true;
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

        allDarkPalettes = map (s: kromaLib.mkPalette { scheme = s; }) (
          builtins.attrValues kromaLib.palettes
        );
        allPalettes = allDarkPalettes ++ [
          lightPalette
          catppuccinLatte
        ];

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
            style = (builtins.head (kromaLib.targets.mkZedTheme { palette = p; }).themes).style;
            elevated = style."elevated_surface.background";
          in
          style."element.hover" != elevated
          && style."element.active" != elevated
          && style."element.selected" != elevated
          && style."ghost_element.hover" != elevated
          && style."ghost_element.active" != elevated
          && style."ghost_element.selected" != elevated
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
      zellijQuoted = true;
      zellijStructured = true;
      btopAvailableFixed = true;
      zedHasPlayers = true;
      zedHighlightsDistinct = true;
      zedSyntaxComplete = true;
      yaziHasIconAndFiletype = true;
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
      surface = "#1a1a1e";
      surface_container = "#242428";
      hasTerminal = true;
      greeterSurfaceVariant = "#242428";
      greeterOutline = "#323238";
      greeterShadow = "#000000";
    };
  };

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
        lucioleRendered = (kromaLib.targets.mkLuciolePalette darkDiscord).colors.primary == "#5197ed";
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
          lib.hasInfix ''color-link default "#c8c7c7,#1a1a1e"''
            cfgFiles."micro/colorschemes/dark-discord.micro".source.text;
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
      customSplice = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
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

  testNixosGraphicalHeadlessDisabledAndBridge = {
    expr = {
      consoleCount = builtins.length nixosGraphicalEval.config.console.colors;
      dconfGraphical = nixosGraphicalEval.config.programs.dconf.enable;
      dconfDarkScheme =
        (builtins.head nixosGraphicalEval.config.programs.dconf.profiles.user.databases)
        .settings."org/gnome/desktop/interface".color-scheme;
      xcursorEnv = nixosGraphicalEval.config.environment.sessionVariables.XCURSOR_THEME;
      fontconfigOrderPreservesFallback =
        nixosGraphicalEval.config.fonts.fontconfig.defaultFonts.monospace;
      qtGraphical = nixosGraphicalEval.config.qt.enable;
      greeterPrimaryOverride =
        nixosGraphicalEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.primary;
      greeterSiblingKept =
        nixosGraphicalEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.surface_variant;
      limineBackdrop = nixosGraphicalEval.config.boot.loader.limine.style.backdrop;
      limineBg = nixosGraphicalEval.config.boot.loader.limine.style.graphicalTerminal.background;
      limineBrandingOverride = nixosGraphicalEval.config.boot.loader.limine.style.interface.brandingColor;
      limineHelpKept = nixosGraphicalEval.config.boot.loader.limine.style.interface.helpColor;
      limineHeadlessOff = !nixosHeadlessEval.config.kroma.targets.limine.enable;
      etcRendered = nixosGraphicalEval.config.environment.etc."kroma-test.toml".source.text;
      # End-to-end bridge: user override on `semantic.border` must keep NixOS `semantic.accent` and `ansi.normal.red`.
      bridgedBorder = bridgedHjemEval.config.kroma.palette.semantic.border;
      bridgedAccentKept = bridgedHjemEval.config.kroma.palette.semantic.accent;
      bridgedAnsiKept = bridgedHjemEval.config.kroma.palette.ansi.normal.red;
      bridgedThemePkgDeduped = bridgedHjemEval.config.kroma.targets.gtk.themePackage == null;
      # Per-user scheme override must auto-detect light polarity and NOT inherit NixOS dark semantic overrides.
      bridgedSchemeOverridePolarity = bridgedHjemSchemeOverrideEval.config.kroma.polarity;
      bridgedSchemeOverrideAccent = bridgedHjemSchemeOverrideEval.config.kroma.palette.semantic.accent;
      # Headless host must not enable GTK/Qt.
      headlessGtkOff = !nixosHeadlessEval.config.kroma.targets.gtk.enable;
      headlessQtOff = !nixosHeadlessEval.config.kroma.targets.qt.enable;
      headlessDconfOff = !nixosHeadlessEval.config.programs.dconf.enable;
      # Disabled kroma on NixOS still keeps user `kroma.*` options valid (with enable = false).
      disabledBridgedClean =
        !disabledBridgedHjemEval.config.kroma.enable
        && disabledBridgedHjemEval.config.xdg.config.files == { };
      # Explicit integration opt-out leaves extraModules/sharedModules empty.
      noIntegrationBridgeEmpty = nixosNoIntegrationEval.config.hjem.extraModules == [ ];
      noIntegrationHmBridgeEmpty = nixosNoIntegrationEval.config.home-manager.sharedModules == [ ];
    };
    expected = {
      consoleCount = 16;
      dconfGraphical = true;
      dconfDarkScheme = "prefer-dark";
      xcursorEnv = "Bibata-Modern-Classic";
      fontconfigOrderPreservesFallback = [
        "JetBrainsMono Nerd Font"
        "Symbols Nerd Font"
      ];
      qtGraphical = true;
      greeterPrimaryOverride = "#ff0000";
      greeterSiblingKept = "#242428";
      limineBackdrop = "1a1a1e";
      limineBg = "501a1a1e";
      limineBrandingOverride = "ff0000";
      limineHelpKept = "84848c";
      limineHeadlessOff = true;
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
      bridgedSchemeOverridePolarity = "light";
      bridgedSchemeOverrideAccent = "076678";
      headlessGtkOff = true;
      headlessQtOff = true;
      headlessDconfOff = true;
      disabledBridgedClean = true;
      noIntegrationBridgeEmpty = true;
      noIntegrationHmBridgeEmpty = true;
    };
  };

  testHomeManagerBridgeAndTargets = {
    expr = {
      border = bridgedHmEval.config.kroma.palette.semantic.border;
      accentKept = bridgedHmEval.config.kroma.palette.semantic.accent;
      gtk4Rendered =
        lib.hasInfix "@define-color accent_bg_color #5197ed;"
          bridgedHmEval.config.xdg.configFile."gtk-4.0/gtk.css".source.text;
      qt6Rendered =
        lib.hasInfix "custom_palette=true"
          bridgedHmEval.config.xdg.configFile."qt6ct/qt6ct.conf".source.text;
      kdeSchemeRendered =
        lib.hasInfix "ColorScheme=dark-discord"
          bridgedHmEval.config.xdg.dataFile."color-schemes/dark-discord.colors".source.text;
      kdeGlobalsCopiedViaActivation = bridgedHmEval.config.home.activation ? kromaKdeglobals;
      herdrCopiedViaActivation = bridgedHmEval.config.home.activation ? kromaHerdrTheme;
      herdrNotSymlinked = !(bridgedHmEval.config.xdg.configFile ? "herdr-app/themes/dark-discord.json");
      hasLuciole = bridgedHmEval.config.xdg.configFile ? "luciole/colors.toml";
      umbrielRendered =
        lib.hasInfix ''focused = "#5197edFF"''
          bridgedHmEval.config.xdg.configFile."umbriel/kroma.toml".source.text;
      microRendered =
        lib.hasInfix "color-link default"
          bridgedHmEval.config.xdg.configFile."micro/colorschemes/dark-discord.micro".source.text;
      hasNoctaliaConfig = bridgedHmEval.config.xdg.configFile ? "noctalia/config.toml";
      # User `.text` override on a kroma-managed HM file must win without mkDefault collision.
      btopTextOverrideWon =
        bridgedHmEval.config.xdg.configFile."btop/themes/dark-discord.theme".source.text
        == "# user btop override\n";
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
      templateRendered = bridgedHmEval.config.xdg.configFile."hm-custom.toml".source.text;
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
      btopTextOverrideWon = true;
      footBg = "1a1a1e";
      kittyBg = "#1a1a1e";
      kittyFontNotShadowed = true;
      ghosttyTheme = "dark-discord";
      alacrittyBg = "#1a1a1e";
      fuzzelBorder = "5197edff";
      starshipPalette = "dark-discord";
      yaziHasTabs = true;
      zedHasTheme = true;
      hmBtopSelected = "dark-discord";
      hmMicroSelected = "dark-discord";
      hmDconfDark = "prefer-dark";
      spliceAccent = "#5197ed";
      templateRendered = ''
        [colors]
        accent = "#5197ed"
        background = "#1a1a1e"
        mode = "dark"
      '';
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
