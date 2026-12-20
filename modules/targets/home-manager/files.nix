{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  json = pkgs.formats.json { };
  toml = pkgs.formats.toml { };

  hasProg = name: options ? programs && options.programs ? ${name};
  progEnabled = name: hasProg name && config.programs.${name}.enable;
  hasHomeActivation = options ? home && options.home ? activation;
  configHomeExpr =
    if options ? xdg && options.xdg ? configHome then
      lib.escapeShellArg config.xdg.configHome
    else
      ''"''${XDG_CONFIG_HOME:-$HOME/.config}"'';

  entryAfterWriteBoundary =
    script:
    if lib ? hm && lib.hm ? dag then
      lib.hm.dag.entryAfter [ "writeBoundary" ] script
    else
      {
        data = script;
        before = [ ];
        after = [ "writeBoundary" ];
      };

  noctaliaPalette = kromaLib.targets.mkNoctaliaPalette cfg.palette;
  noctaliaPaletteFile = json.generate "${cfg.name}.json" noctaliaPalette;
  noctaliaConfig = lib.recursiveUpdate {
    theme = {
      mode = cfg.polarity;
      shell_mode = "follow";
      source = "custom";
      custom_palette = cfg.name;
      templates = {
        enable_builtin_templates = false;
        enable_community_templates = false;
      };
    };
  } cfg.targets.noctalia.extraConfig;

  luciolePaletteFile = toml.generate "kroma-${cfg.name}-luciole.toml" (
    kromaLib.targets.mkLuciolePalette cfg.palette
  );
  umbrielThemeFile = pkgs.writeText "kroma-${cfg.name}-umbriel.toml" (
    kromaLib.targets.mkUmbrielTheme cfg.palette
  );
  btopThemeFile = pkgs.writeText "kroma-${cfg.name}-btop.theme" (
    kromaLib.targets.mkBtopTheme {
      palette = cfg.palette;
      opacity = cfg.opacity.terminal;
    }
  );
  herdrThemeFile = json.generate "kroma-${cfg.name}-herdr.json" (
    kromaLib.targets.mkHerdrTheme cfg.palette
  );
  microSchemeFile = pkgs.writeText "kroma-${cfg.name}.micro" (
    kromaLib.targets.mkMicroColorscheme cfg.palette
  );
in
{
  options.kroma.targets = {
    noctalia = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = cfg.targets.noctalia.manageConfig;
        description = "Install a Noctalia v5 Format 2 custom palette JSON at `$XDG_CONFIG_HOME/noctalia/palettes/<name>.json`.";
      };
      manageConfig = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Also write `$XDG_CONFIG_HOME/noctalia/config.toml` selecting this custom palette.";
      };
      extraConfig = lib.mkOption {
        type = toml.type;
        default = { };
        description = "Extra TOML settings merged into `noctalia/config.toml` when `manageConfig = true`.";
      };
      palette = lib.mkOption {
        type = lib.types.raw;
        readOnly = true;
        description = "Generated Noctalia Format 2 palette attrset.";
      };
      paletteFile = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        readOnly = true;
        description = "Generated Noctalia Format 2 palette JSON derivation.";
      };
    };

    luciole = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Install a Luciole 28-role color palette at `$XDG_CONFIG_HOME/luciole/colors.toml`.";
      };
      paletteFile = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        readOnly = true;
        description = "Generated Luciole `colors.toml` derivation.";
      };
    };

    umbriel = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Write Umbriel colors to `$XDG_CONFIG_HOME/umbriel/<fileName>`.";
      };
      fileName = lib.mkOption {
        type = lib.types.str;
        default = "kroma.toml";
        description = "Filename under `$XDG_CONFIG_HOME/umbriel/`.";
      };
      themeFile = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        readOnly = true;
        description = "Generated Umbriel theme TOML derivation.";
      };
    };

    btop.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "btop";
      description = "Install a btop theme at `$XDG_CONFIG_HOME/btop/themes/<name>.theme` and select it when `programs.btop.enable` is true.";
    };

    herdr.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a Herdr theme JSON at `$XDG_CONFIG_HOME/herdr-app/themes/<name>.json`.";
    };

    micro.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "micro";
      description = "Install a Micro colorscheme at `$XDG_CONFIG_HOME/micro/colorschemes/<name>.micro` and select it when `programs.micro.enable` is true.";
    };
  };

  config = lib.mkMerge [
    {
      kroma.targets = {
        noctalia = {
          palette = if cfg.palette != null then noctaliaPalette else null;
          paletteFile = if cfg.palette != null then noctaliaPaletteFile else null;
        };
        luciole.paletteFile = if cfg.palette != null then luciolePaletteFile else null;
        umbriel.themeFile = if cfg.palette != null then umbrielThemeFile else null;
      };
    }

    (lib.mkIf (cfg.enable && cfg.palette != null) {
      xdg.configFile =
        lib.optionalAttrs cfg.targets.noctalia.enable (
          {
            "noctalia/palettes/${cfg.name}.json".source = lib.mkOverride 1100 noctaliaPaletteFile;
          }
          // lib.optionalAttrs cfg.targets.noctalia.manageConfig {
            "noctalia/config.toml".source = lib.mkOverride 1100 (
              toml.generate "noctalia-config.toml" noctaliaConfig
            );
          }
        )
        // lib.optionalAttrs cfg.targets.luciole.enable {
          "luciole/colors.toml".source = lib.mkOverride 1100 luciolePaletteFile;
        }
        // lib.optionalAttrs cfg.targets.umbriel.enable {
          "umbriel/${cfg.targets.umbriel.fileName}".source = lib.mkOverride 1100 umbrielThemeFile;
        }
        // lib.optionalAttrs cfg.targets.btop.enable {
          "btop/themes/${cfg.name}.theme".source = lib.mkOverride 1100 btopThemeFile;
        }
        // lib.optionalAttrs (!hasHomeActivation && cfg.targets.herdr.enable) {
          "herdr-app/themes/${cfg.name}.json".source = lib.mkOverride 1100 herdrThemeFile;
        }
        // lib.optionalAttrs cfg.targets.micro.enable {
          "micro/colorschemes/${cfg.name}.micro".source = lib.mkOverride 1100 microSchemeFile;
        };
    })

    # Copy Herdr's theme as a regular 0644 file because herdr-app rejects symlinks
    # whose canonical path points into /nix/store.
    (lib.optionalAttrs hasHomeActivation {
      home.activation = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.herdr.enable) {
        kromaHerdrTheme = entryAfterWriteBoundary ''
          target=${configHomeExpr}/herdr-app/themes/${lib.escapeShellArg cfg.name}.json
          if [ -L "$target" ]; then
            run ${pkgs.coreutils}/bin/rm -f "$target"
          fi
          run ${pkgs.coreutils}/bin/install -Dm0644 ${lib.escapeShellArg herdrThemeFile} "$target"
        '';
      };
    })
  ];
}
