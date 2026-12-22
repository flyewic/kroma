{ kromaLib, spliceLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  tpl = import ./_templates.nix { inherit spliceLib lib; };

  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  hasPointerCursor = options ? home && options.home ? pointerCursor;
  hasFontconfig =
    options ? fonts && options.fonts ? fontconfig && options.fonts.fontconfig ? defaultFonts;
  f = cfg.fonts;
  hasAnyFontName =
    f.monospace.name != null
    || f.sansSerif.name != null
    || f.serif.name != null
    || f.emoji.name != null;

  userPackages = lib.filter (p: p != null) [
    cfg.fonts.monospace.package
    cfg.fonts.sansSerif.package
    cfg.fonts.serif.package
    cfg.fonts.emoji.package
    cfg.cursor.package
    cfg.icons.package
  ];
in
{
  key = "kroma-home-manager";

  imports = [
    (import ./shared.nix { inherit kromaLib spliceLib; })
    (import ./targets/home-manager/gtk.nix { inherit kromaLib; })
    (import ./targets/home-manager/qt.nix { inherit kromaLib; })
    (import ./targets/home-manager/kde.nix { inherit kromaLib; })
    (import ./targets/_common/files.nix {
      inherit kromaLib;
      backend = "home-manager";
    })
    (import ./targets/_common/programs.nix {
      inherit kromaLib;
      backend = "home-manager";
    })
    (import ./targets/splice.nix)
  ];

  options.kroma = {
    installPackages = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install configured font, icon, and cursor packages into `home.packages`.";
    };

    templates = {
      xdgConfigFiles = lib.mkOption {
        type = lib.types.attrsOf tpl.templateEntryType;
        default = { };
        description = "Template files using `@kroma:` markers rendered into `xdg.configFile.<name>.source`.";
      };

      xdgConfigDirs = lib.mkOption {
        type = lib.types.attrsOf tpl.dirEntryType;
        default = { };
        description = "Template directories using `@kroma:` markers recursively rendered into `xdg.configFile`.";
      };

      files = lib.mkOption {
        type = lib.types.attrsOf tpl.templateEntryType;
        default = { };
        description = "Template files using `@kroma:` markers rendered into `home.file.<name>.source`.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.enable && cfg.installPackages && userPackages != [ ]) {
      home.packages = userPackages;
    })

    (lib.optionalAttrs hasPointerCursor {
      home.pointerCursor =
        lib.mkIf (cfg.enable && isLinux && cfg.cursor.name != null && cfg.cursor.package != null)
          {
            enable = lib.mkDefault true;
            name = lib.mkDefault cfg.cursor.name;
            package = lib.mkDefault cfg.cursor.package;
            size = lib.mkDefault cfg.cursor.size;
            gtk.enable = lib.mkDefault true;
          };
    })

    (lib.optionalAttrs hasFontconfig {
      fonts.fontconfig = lib.mkIf (cfg.enable && isLinux && hasAnyFontName) {
        enable = lib.mkDefault true;
        defaultFonts =
          lib.optionalAttrs (f.monospace.name != null) {
            monospace = lib.mkOrder 600 [ f.monospace.name ];
          }
          // lib.optionalAttrs (f.sansSerif.name != null) {
            sansSerif = lib.mkOrder 600 [ f.sansSerif.name ];
          }
          // lib.optionalAttrs (f.serif.name != null) {
            serif = lib.mkOrder 600 [ f.serif.name ];
          }
          // lib.optionalAttrs (f.emoji.name != null) {
            emoji = lib.mkOrder 600 [ f.emoji.name ];
          };
      };
    })

    (lib.mkIf
      (
        cfg.enable
        && cfg.palette != null
        && (cfg.templates.xdgConfigFiles != { } || cfg.templates.xdgConfigDirs != { })
      )
      {
        xdg.configFile = lib.mkMerge (
          (tpl.renderDirEntries pkgs cfg cfg.templates.xdgConfigDirs)
          ++ [ (tpl.renderFileEntries pkgs cfg cfg.templates.xdgConfigFiles) ]
        );
      }
    )

    (lib.mkIf (cfg.enable && cfg.palette != null && cfg.templates.files != { }) {
      home.file = tpl.renderFileEntries pkgs cfg cfg.templates.files;
    })
  ];
}
