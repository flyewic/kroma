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
    (import ./targets/home-manager/files.nix { inherit kromaLib; })
    (import ./targets/home-manager/programs.nix { inherit kromaLib; })
    (import ./targets/hjem/splice.nix)
  ];

  options.kroma = {
    installPackages = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install configured font, icon, and cursor packages into `home.packages` (automatically defaulted to `false` when forwarded from NixOS).";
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
    (lib.optionalAttrs (options ? assertions) {
      assertions = [
        {
          assertion = !cfg.enable || cfg.scheme != null;
          message = "kroma.enable is true, but kroma.scheme is null. Set kroma.scheme to a base16 attrset (e.g. kroma.lib.palettes.dark-discord) or YAML path.";
        }
      ];
    })

    (lib.mkIf (cfg.enable && cfg.installPackages && userPackages != [ ]) {
      home.packages = userPackages;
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
