{
  kromaLib,
  backend,
}:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonLib = import ./lib.nix;
  isHm = backend == "home-manager";
  cfg = config.kroma;
  t = cfg.targets;

  hasProg =
    name:
    if isHm then
      options ? programs && options.programs ? ${name}
    else
      options ? rum && options.rum ? programs && options.rum.programs ? ${name};

  progEnabled =
    name:
    hasProg name
    && (if isHm then config.programs.${name}.enable else config.rum.programs.${name}.enable);

  setProg =
    name: value:
    lib.optionalAttrs (hasProg name) (
      if isHm then
        {
          programs.${name} = value;
        }
      else
        {
          rum.programs.${name} = value;
        }
    );

  progPrefix = if isHm then "Home Manager `programs" else "`rum.programs";
  zedProgName = if isHm then "zed-editor" else "zed";
  zedSettingsAttr = if isHm then "userSettings" else "settings";

  footColorSection = if cfg.polarity == "dark" then "colors-dark" else "colors-light";
  alacrittyColors = kromaLib.targets.mkAlacrittyColors cfg.palette;
  kittyHasFont =
    isHm && hasProg "kitty" && options.programs.kitty ? font && config.programs.kitty.font != null;
  kittyHasFontSize = kittyHasFont && (config.programs.kitty.font.size or null) != null;

  ghosttyFontSize = commonLib.ghosttyFontSize pkgs cfg;
  fuzzelMainSettings =
    lib.optionalAttrs (cfg.fonts.monospace.name != null) {
      font = lib.mkDefault "${cfg.fonts.monospace.name}:size=${toString cfg.fonts.sizes.popups}";
    }
    // lib.optionalAttrs (cfg.icons.active != null) {
      icon-theme = lib.mkDefault cfg.icons.active;
    };

  enabled = cfg.enable && cfg.palette != null;
in
{
  options.kroma.targets = {
    foot.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "foot";
      description = "Theme ${progPrefix}.foot`.";
    };
    kitty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "kitty";
      description = "Theme ${progPrefix}.kitty`.";
    };
    ghostty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "ghostty";
      description = "Theme ${progPrefix}.ghostty`.";
    };
    alacritty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "alacritty";
      description = "Theme ${progPrefix}.alacritty`.";
    };
    fuzzel.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "fuzzel";
      description = "Theme ${progPrefix}.fuzzel`.";
    };
    starship.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "starship";
      description = "Theme ${progPrefix}.starship`.";
    };
    yazi.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "yazi";
      description = "Theme ${progPrefix}.yazi`.";
    };
    zed.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled zedProgName;
      description = "Theme ${progPrefix}.${zedProgName}`.";
    };
  };

  config = lib.mkMerge (
    [
      (setProg "foot" {
        settings = lib.mkIf (enabled && t.foot.enable) {
          ${footColorSection} = lib.mapAttrs (_: lib.mkDefault) (
            kromaLib.targets.mkFootColors cfg.palette
            // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
              alpha = cfg.opacity.terminal;
            }
          );
          main = {
            initial-color-theme = lib.mkDefault cfg.polarity;
          }
          // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
            font = lib.mkDefault "${cfg.fonts.monospace.name}:size=${toString cfg.fonts.sizes.terminal}";
          };
        };
      })

      (setProg "kitty" {
        settings = lib.mkIf (enabled && t.kitty.enable) (
          lib.mapAttrs (_: lib.mkDefault) (kromaLib.targets.mkKittyColors cfg.palette)
          // lib.optionalAttrs (cfg.fonts.monospace.name != null && !kittyHasFont) {
            font_family = lib.mkDefault cfg.fonts.monospace.name;
          }
          // lib.optionalAttrs (cfg.fonts.monospace.name != null && !kittyHasFontSize) {
            font_size = lib.mkDefault cfg.fonts.sizes.terminal;
          }
          // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
            background_opacity = lib.mkDefault cfg.opacity.terminal;
          }
        );
      })

      (setProg "ghostty" (
        lib.mkIf (enabled && t.ghostty.enable) {
          themes.${cfg.name} = lib.mapAttrs (_: lib.mkDefault) (kromaLib.targets.mkGhosttyTheme cfg.palette);
          settings = {
            theme = lib.mkDefault cfg.name;
          }
          // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
            font-family = lib.mkDefault cfg.fonts.monospace.name;
            font-size = lib.mkDefault ghosttyFontSize;
          }
          // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
            background-opacity = lib.mkDefault cfg.opacity.terminal;
          };
        }
      ))

      (setProg "alacritty" {
        settings = lib.mkIf (enabled && t.alacritty.enable) (
          {
            colors = lib.mapAttrs (_: lib.mapAttrs (_: lib.mkDefault)) alacrittyColors;
          }
          // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
            font = {
              normal.family = lib.mkDefault cfg.fonts.monospace.name;
              bold.family = lib.mkDefault cfg.fonts.monospace.name;
              italic.family = lib.mkDefault cfg.fonts.monospace.name;
              bold_italic.family = lib.mkDefault cfg.fonts.monospace.name;
              size = lib.mkDefault cfg.fonts.sizes.terminal;
            };
          }
          // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
            window.opacity = lib.mkDefault cfg.opacity.terminal;
          }
        );
      })

      (setProg "fuzzel" {
        settings = lib.mkIf (enabled && t.fuzzel.enable) (
          {
            colors = lib.mapAttrs (_: lib.mkDefault) (
              kromaLib.targets.mkFuzzelColors {
                inherit (cfg) palette;
                opacity = cfg.opacity.popups;
              }
            );
          }
          // lib.optionalAttrs (fuzzelMainSettings != { }) {
            main = fuzzelMainSettings;
          }
        );
      })

      (setProg "starship" {
        settings = lib.mkIf (enabled && t.starship.enable) {
          palette = lib.mkDefault cfg.name;
          palettes.${cfg.name} = lib.mapAttrs (_: lib.mkDefault) (
            kromaLib.targets.mkStarshipPalette cfg.palette
          );
        };
      })

      (setProg "yazi" {
        theme = lib.mkIf (enabled && t.yazi.enable) (
          lib.mapAttrsRecursive (_: lib.mkDefault) (kromaLib.targets.mkYaziTheme cfg.palette)
        );
      })

      (setProg zedProgName (
        lib.mkIf (enabled && t.zed.enable) {
          themes.${cfg.name} = lib.mkDefault (
            kromaLib.targets.mkZedTheme {
              inherit (cfg) palette;
              name = cfg.palette.name;
            }
          );
          ${zedSettingsAttr} = {
            theme = lib.mkDefault {
              mode = "system";
              dark = cfg.palette.name;
              light = cfg.palette.name;
            };
          }
          // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
            buffer_font_family = lib.mkDefault cfg.fonts.monospace.name;
            buffer_font_size = lib.mkDefault (commonLib.ptToPx cfg.fonts.sizes.terminal);
          }
          // lib.optionalAttrs (cfg.fonts.sansSerif.name != null) {
            ui_font_family = lib.mkDefault cfg.fonts.sansSerif.name;
            ui_font_size = lib.mkDefault (commonLib.ptToPx cfg.fonts.sizes.applications);
          };
        }
      ))
    ]
    ++ lib.optionals isHm [
      (setProg "btop" {
        settings = lib.mkIf (enabled && t.btop.enable) (
          {
            color_theme = lib.mkDefault cfg.name;
          }
          // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
            theme_background = lib.mkDefault false;
          }
        );
      })

      (setProg "micro" {
        settings = lib.mkIf (enabled && t.micro.enable) {
          colorscheme = lib.mkDefault cfg.name;
        };
      })
    ]
  );
}
