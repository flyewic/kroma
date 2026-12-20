{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.umbriel;
  themeFile = pkgs.writeText "kroma-${cfg.name}-umbriel.toml" (
    kromaLib.targets.mkUmbrielTheme cfg.palette
  );
in
{
  options.kroma.targets.umbriel = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Write Umbriel colors to `$XDG_CONFIG_HOME/umbriel/<fileName>` (include via `[include.optional] files = [\"kroma.toml\"]`).";
    };

    fileName = lib.mkOption {
      type = lib.types.str;
      default = "kroma.toml";
      description = "Filename under `$XDG_CONFIG_HOME/umbriel/` to write the generated theme to.";
    };

    themeFile = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      readOnly = true;
      description = "Generated Umbriel theme TOML derivation (usable in `reloadTriggers`).";
    };
  };

  config = lib.mkMerge [
    {
      kroma.targets.umbriel.themeFile = if cfg.palette != null then themeFile else null;
    }

    (lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
      xdg.config.files."umbriel/${t.fileName}".source = lib.mkDefault themeFile;
    })
  ];
}
