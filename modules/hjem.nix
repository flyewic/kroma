{ kromaLib, spliceLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  tpl = import ./_templates.nix { inherit spliceLib lib; };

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
  key = "kroma-hjem";

  imports = [
    (import ./shared.nix { inherit kromaLib spliceLib; })
    (import ./targets/hjem/gtk.nix { inherit kromaLib; })
    (import ./targets/hjem/qt.nix { inherit kromaLib; })
    (import ./targets/hjem/kde.nix { inherit kromaLib; })
    (import ./targets/_common/files.nix {
      inherit kromaLib;
      backend = "hjem";
    })
    (import ./targets/_common/programs.nix {
      inherit kromaLib;
      backend = "hjem";
    })
    (import ./targets/splice.nix)
  ];

  options.kroma = {
    installPackages = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install configured font, icon, and cursor packages into Hjem `packages`.";
    };

    templates = {
      xdgConfigFiles = lib.mkOption {
        type = lib.types.attrsOf tpl.templateEntryType;
        default = { };
        description = "Template files using `@kroma:` markers rendered into `xdg.config.files.<name>.source`.";
      };

      xdgConfigDirs = lib.mkOption {
        type = lib.types.attrsOf tpl.dirEntryType;
        default = { };
        description = "Template directories using `@kroma:` markers recursively rendered into `xdg.config.files`.";
      };

      files = lib.mkOption {
        type = lib.types.attrsOf tpl.templateEntryType;
        default = { };
        description = "Template files using `@kroma:` markers rendered into `files.<name>.source` (`$HOME`-relative).";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf (cfg.enable && cfg.installPackages && userPackages != [ ]) {
      packages = userPackages;
    })

    (lib.mkIf
      (
        cfg.enable
        && cfg.palette != null
        && (cfg.templates.xdgConfigFiles != { } || cfg.templates.xdgConfigDirs != { })
      )
      {
        xdg.config.files = lib.mkMerge (
          (tpl.renderDirEntries pkgs cfg cfg.templates.xdgConfigDirs)
          ++ [ (tpl.renderFileEntries pkgs cfg cfg.templates.xdgConfigFiles) ]
        );
      }
    )

    (lib.mkIf (cfg.enable && cfg.palette != null && cfg.templates.files != { }) {
      files = tpl.renderFileEntries pkgs cfg cfg.templates.files;
    })
  ];
}
