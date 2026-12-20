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
  key = "kroma-hjem";

  imports = [
    (import ./shared.nix { inherit kromaLib spliceLib; })
    (import ./targets/hjem/gtk.nix { inherit kromaLib; })
    (import ./targets/hjem/qt.nix { inherit kromaLib; })
    (import ./targets/hjem/kde.nix { inherit kromaLib; })
    (import ./targets/hjem/noctalia.nix { inherit kromaLib; })
    (import ./targets/hjem/luciole.nix { inherit kromaLib; })
    (import ./targets/hjem/umbriel.nix { inherit kromaLib; })
    (import ./targets/hjem/foot.nix { inherit kromaLib; })
    (import ./targets/hjem/kitty.nix { inherit kromaLib; })
    (import ./targets/hjem/ghostty.nix { inherit kromaLib; })
    (import ./targets/hjem/alacritty.nix { inherit kromaLib; })
    (import ./targets/hjem/fuzzel.nix { inherit kromaLib; })
    (import ./targets/hjem/starship.nix { inherit kromaLib; })
    (import ./targets/hjem/btop.nix { inherit kromaLib; })
    (import ./targets/hjem/yazi.nix { inherit kromaLib; })
    (import ./targets/hjem/zed.nix { inherit kromaLib; })
    (import ./targets/hjem/herdr.nix { inherit kromaLib; })
    (import ./targets/hjem/micro.nix { inherit kromaLib; })
    (import ./targets/hjem/splice.nix)
  ];

  options.kroma = {
    installPackages = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install configured font, icon, and cursor packages into Hjem `packages` (automatically defaulted to `false` when forwarded from NixOS, which already installs them system-wide).";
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
    (lib.optionalAttrs (options ? assertions) {
      assertions = [
        {
          assertion = !cfg.enable || cfg.scheme != null;
          message = "kroma.enable is true, but kroma.scheme is null. Set kroma.scheme to a base16 attrset (e.g. kroma.lib.palettes.dark-discord) or YAML path.";
        }
      ];
    })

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
