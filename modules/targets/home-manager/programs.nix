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
  hasProg = name: options ? programs && options.programs ? ${name};
  progEnabled = name: hasProg name && config.programs.${name}.enable;

  footColorSection = if cfg.polarity == "dark" then "colors-dark" else "colors-light";
  alacrittyColors = kromaLib.targets.mkAlacrittyColors cfg.palette;
  kittyHasFont =
    hasProg "kitty" && options.programs.kitty ? font && config.programs.kitty.font != null;
  kittyHasFontSize = kittyHasFont && (config.programs.kitty.font.size or null) != null;

  # Zed uses px; Ghostty uses 72 DPI on macOS vs 96 DPI on Linux.
  ptToPx = pt: builtins.floor (pt * 4.0 / 3.0 + 0.5);
  ghosttyFontSize =
    if pkgs.stdenv.hostPlatform.isDarwin then
      ptToPx cfg.fonts.sizes.terminal
    else
      cfg.fonts.sizes.terminal;
  fuzzelMainSettings =
    lib.optionalAttrs (cfg.fonts.monospace.name != null) {
      font = lib.mkDefault "${cfg.fonts.monospace.name}:size=${toString cfg.fonts.sizes.popups}";
    }
    // lib.optionalAttrs (cfg.icons.active != null) {
      icon-theme = lib.mkDefault cfg.icons.active;
    };
in
{
  options.kroma.targets = {
    foot.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "foot";
      description = "Theme Home Manager `programs.foot`.";
    };
    kitty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "kitty";
      description = "Theme Home Manager `programs.kitty`.";
    };
    ghostty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "ghostty";
      description = "Theme Home Manager `programs.ghostty`.";
    };
    alacritty.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "alacritty";
      description = "Theme Home Manager `programs.alacritty`.";
    };
    fuzzel.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "fuzzel";
      description = "Theme Home Manager `programs.fuzzel`.";
    };
    starship.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "starship";
      description = "Theme Home Manager `programs.starship`.";
    };
    yazi.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "yazi";
      description = "Theme Home Manager `programs.yazi`.";
    };
    zed.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && progEnabled "zed-editor";
      description = "Theme Home Manager `programs.zed-editor`.";
    };
  };

  config = lib.mkMerge [
    (lib.optionalAttrs (hasProg "foot") {
      programs.foot.settings = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.foot.enable) {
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

    (lib.optionalAttrs (hasProg "kitty") {
      programs.kitty.settings = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.kitty.enable) (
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

    (lib.optionalAttrs (hasProg "ghostty") {
      programs.ghostty = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.ghostty.enable) {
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
      };
    })

    (lib.optionalAttrs (hasProg "alacritty") {
      programs.alacritty.settings =
        lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.alacritty.enable)
          (
            {
              colors = {
                primary = lib.mapAttrs (_: lib.mkDefault) alacrittyColors.primary;
                cursor = lib.mapAttrs (_: lib.mkDefault) alacrittyColors.cursor;
                selection = lib.mapAttrs (_: lib.mkDefault) alacrittyColors.selection;
                normal = lib.mapAttrs (_: lib.mkDefault) alacrittyColors.normal;
                bright = lib.mapAttrs (_: lib.mkDefault) alacrittyColors.bright;
              };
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

    (lib.optionalAttrs (hasProg "fuzzel") {
      programs.fuzzel.settings =
        lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.fuzzel.enable)
          (
            {
              colors = lib.mapAttrs (_: lib.mkDefault) (
                kromaLib.targets.mkFuzzelColors {
                  palette = cfg.palette;
                  opacity = cfg.opacity.popups;
                }
              );
            }
            // lib.optionalAttrs (fuzzelMainSettings != { }) {
              main = fuzzelMainSettings;
            }
          );
    })

    (lib.optionalAttrs (hasProg "starship") {
      programs.starship.settings =
        lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.starship.enable)
          {
            palette = lib.mkDefault cfg.name;
            palettes.${cfg.name} = lib.mapAttrs (_: lib.mkDefault) (
              kromaLib.targets.mkStarshipPalette cfg.palette
            );
          };
    })

    (lib.optionalAttrs (hasProg "yazi") {
      programs.yazi.theme = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.yazi.enable) (
        lib.mapAttrsRecursive (_: lib.mkDefault) (kromaLib.targets.mkYaziTheme cfg.palette)
      );
    })

    (lib.optionalAttrs (hasProg "zed-editor") {
      programs.zed-editor = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.zed.enable) {
        themes.${cfg.name} = lib.mkDefault (
          kromaLib.targets.mkZedTheme {
            palette = cfg.palette;
            name = cfg.palette.name;
          }
        );
        userSettings = {
          theme = lib.mkDefault {
            mode = "system";
            dark = cfg.palette.name;
            light = cfg.palette.name;
          };
        }
        // lib.optionalAttrs (cfg.fonts.monospace.name != null) {
          buffer_font_family = lib.mkDefault cfg.fonts.monospace.name;
          buffer_font_size = lib.mkDefault (ptToPx cfg.fonts.sizes.terminal);
        }
        // lib.optionalAttrs (cfg.fonts.sansSerif.name != null) {
          ui_font_family = lib.mkDefault cfg.fonts.sansSerif.name;
          ui_font_size = lib.mkDefault (ptToPx cfg.fonts.sizes.applications);
        };
      };
    })

    (lib.optionalAttrs (hasProg "btop") {
      programs.btop.settings = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.btop.enable) (
        {
          color_theme = lib.mkDefault cfg.name;
        }
        // lib.optionalAttrs (cfg.opacity.terminal < 1.0) {
          theme_background = lib.mkDefault false;
        }
      );
    })

    (lib.optionalAttrs (hasProg "micro") {
      programs.micro.settings = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.micro.enable) {
        colorscheme = lib.mkDefault cfg.name;
      };
    })
  ];
}
