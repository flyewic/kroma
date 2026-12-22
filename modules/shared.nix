{ kromaLib, spliceLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;

  fontSubmodule = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Font family name.";
      };
      package = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        description = "Package providing this font.";
      };
    };
  };

  resolvedSchemeMeta = if cfg.scheme != null then kromaLib.resolveScheme cfg.scheme else { };

  activeIconTheme =
    if cfg.polarity == "dark" then
      (if cfg.icons.dark != null then cfg.icons.dark else cfg.icons.light)
    else if cfg.icons.light != null then
      cfg.icons.light
    else
      cfg.icons.dark;

  computedPalette =
    if cfg.scheme != null then
      kromaLib.mkPalette {
        inherit (cfg)
          scheme
          polarity
          semantic
          ansi
          name
          ;
      }
    else
      null;

  computedVars =
    if computedPalette != null then
      kromaLib.mkTemplateVars {
        palette = computedPalette;
        inherit (cfg)
          name
          fonts
          opacity
          cursor
          ;
      }
    else
      { };

  renderer = spliceLib.mkSplicer {
    prefix = "kroma";
    strict = true;
    keepMarkers = false;
    vars = computedVars;
  };
in
{
  key = "kroma-shared";

  options.kroma = {
    enable = lib.mkEnableOption "kroma declarative theming";

    autoEnable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically enable targets for detected programs and toolkits.";
    };

    name = lib.mkOption {
      type = lib.types.str;
      default = "kroma";
      description = "Theme slug used for named theme files (Noctalia palette, Ghostty, btop, Zed, qtct).";
    };

    polarity = lib.mkOption {
      type = lib.types.enum [
        "dark"
        "light"
      ];
      default = resolvedSchemeMeta.polarity or resolvedSchemeMeta.variant or "dark";
      defaultText = lib.literalExpression ''scheme.polarity or scheme.variant or "dark"'';
      description = "Theme polarity (dark or light). Defaults to the scheme's `polarity` / `variant` (including base16 YAML files).";
    };

    scheme = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.path (lib.types.attrsOf lib.types.anything));
      default = null;
      description = "Base16 color scheme attrset (e.g. `kroma.lib.palettes.dark-discord`) or path to a base16 YAML file.";
    };

    semantic = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Overrides for derived semantic color roles (e.g. `surfaceContainer`, `accent`, `border`).";
    };

    ansi = {
      normal = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Overrides for normal ANSI terminal colors (black..white).";
      };

      bright = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Overrides for bright ANSI terminal colors (black..white).";
      };
    };

    fonts = {
      monospace = lib.mkOption {
        type = fontSubmodule;
        default = { };
        description = "Monospace font.";
      };

      sansSerif = lib.mkOption {
        type = fontSubmodule;
        default = { };
        description = "Sans-serif UI font.";
      };

      serif = lib.mkOption {
        type = fontSubmodule;
        default = { };
        description = "Serif font.";
      };

      emoji = lib.mkOption {
        type = fontSubmodule;
        default = { };
        description = "Emoji font.";
      };

      sizes = {
        terminal = lib.mkOption {
          type = lib.types.number;
          default = 12;
          description = "Terminal font size in pt.";
        };

        applications = lib.mkOption {
          type = lib.types.number;
          default = 11;
          description = "GUI application font size in pt.";
        };

        desktop = lib.mkOption {
          type = lib.types.number;
          default = 10;
          description = "Desktop shell / bar font size in pt.";
        };

        popups = lib.mkOption {
          type = lib.types.number;
          default = 10;
          description = "Popup / notification font size in pt.";
        };
      };
    };

    cursor = {
      name = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Cursor theme name.";
      };

      package = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        description = "Package providing the cursor theme.";
      };

      size = lib.mkOption {
        type = lib.types.int;
        default = 24;
        description = "Cursor size in px.";
      };
    };

    icons = {
      dark = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Icon theme name used in dark polarity.";
      };

      light = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Icon theme name used in light polarity.";
      };

      package = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        description = "Package providing the icon theme.";
      };

      active = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        readOnly = true;
        description = "Resolved icon theme for the active polarity, falling back to the other polarity when only one is set.";
      };
    };

    opacity = {
      terminal = lib.mkOption {
        type = lib.types.numbers.between 0 1;
        default = 1.0;
        description = "Terminal background opacity (0.0 to 1.0).";
      };

      desktop = lib.mkOption {
        type = lib.types.numbers.between 0 1;
        default = 1.0;
        description = "Desktop surface opacity (0.0 to 1.0).";
      };

      popups = lib.mkOption {
        type = lib.types.numbers.between 0 1;
        default = 1.0;
        description = "Popup and launcher opacity (0.0 to 1.0).";
      };
    };

    palette = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Normalized palette computed from `kroma.scheme`, `polarity`, `semantic`, and `ansi`.";
    };

    vars = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Template variable attrset exposed to `@kroma:` templates and `nix-splice`.";
    };

    render = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Render a string containing `@kroma:` markers using `config.kroma.vars`.";
    };

    renderWith = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Render a string containing `@kroma:` markers with extra vars merged over `config.kroma.vars`.";
    };

    renderFile = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Read and render a file containing `@kroma:` markers using `config.kroma.vars`.";
    };

    renderFileWith = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Read and render a file containing `@kroma:` markers with extra vars.";
    };

    renderDir = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Recursively render a directory of `@kroma:` template files into `{ relPath = text; }`.";
    };

    renderDirWith = lib.mkOption {
      type = lib.types.raw;
      readOnly = true;
      description = "Recursively render a directory of `@kroma:` template files with extra vars.";
    };
  };

  config = lib.mkMerge [
    {
      kroma = {
        icons.active = activeIconTheme;
        palette = computedPalette;
        vars = computedVars;
        inherit (renderer)
          render
          renderWith
          renderFile
          renderFileWith
          renderDir
          renderDirWith
          ;
      };
    }

    (lib.optionalAttrs (options ? assertions) {
      assertions = [
        {
          assertion = !cfg.enable || cfg.scheme != null;
          message = "kroma.enable is true, but kroma.scheme is null. Set kroma.scheme to a base16 attrset (e.g. kroma.lib.palettes.dark-discord) or YAML path.";
        }
      ];
    })
  ];
}
