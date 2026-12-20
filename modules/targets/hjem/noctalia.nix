{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.noctalia;
  json = pkgs.formats.json { };
  toml = pkgs.formats.toml { };

  paletteData = kromaLib.targets.mkNoctaliaPalette cfg.palette;
  paletteFile = json.generate "${cfg.name}.json" paletteData;

  defaultConfig = {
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
  };

  mergedConfig = lib.recursiveUpdate defaultConfig t.extraConfig;
in
{
  options.kroma.targets.noctalia = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = t.manageConfig;
      description = "Install a Noctalia v5 Format 2 custom palette JSON at `$XDG_CONFIG_HOME/noctalia/palettes/<name>.json`. Opt-in unless `manageConfig = true`, so non-Noctalia desktops stay untouched.";
    };

    manageConfig = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Also write `$XDG_CONFIG_HOME/noctalia/config.toml` selecting this custom palette. Off by default so kroma never clobbers your Noctalia config.";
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
      description = "Generated Noctalia Format 2 palette JSON derivation (usable in `restartTriggers`).";
    };
  };

  config = lib.mkMerge [
    {
      kroma.targets.noctalia = {
        palette = if cfg.palette != null then paletteData else null;
        paletteFile = if cfg.palette != null then paletteFile else null;
      };
    }

    (lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      xdg.config.files = {
        "noctalia/palettes/${cfg.name}.json" = {
          type = lib.mkDefault "copy";
          source = lib.mkDefault paletteFile;
        };
      }
      // lib.optionalAttrs t.manageConfig {
        "noctalia/config.toml".source = lib.mkDefault (toml.generate "noctalia-config.toml" mergedConfig);
      };
    })
  ];
}
