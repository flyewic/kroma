{ kromaLib, spliceLib }:
{
  config,
  lib,
  ...
}:
let
  cfg = config.kroma;

  templateEntryType = lib.types.coercedTo lib.types.path (source: { inherit source; }) (
    lib.types.submodule {
      options = {
        source = lib.mkOption {
          type = lib.types.path;
          description = "Path to a `@kroma:` template file.";
        };
        vars = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = "Extra variables merged over `config.kroma.vars`.";
        };
      };
    }
  );

  dirEntryType = lib.types.coercedTo lib.types.path (source: { inherit source; }) (
    lib.types.submodule {
      options = {
        source = lib.mkOption {
          type = lib.types.path;
          description = "Path to a directory of `@kroma:` template files.";
        };
        vars = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = "Extra variables merged over `config.kroma.vars`.";
        };
        filter = lib.mkOption {
          type = lib.types.functionTo lib.types.bool;
          default = _relPath: true;
          description = "Predicate on relative paths to include.";
        };
      };
    }
  );

  renderFileEntries =
    entries:
    lib.mapAttrs (
      _: entry:
      let
        extraVars = entry.vars or { };
      in
      {
        text =
          if extraVars == { } then cfg.renderFile entry.source else cfg.renderFileWith extraVars entry.source;
      }
    ) entries;

  renderDirEntries =
    entries:
    lib.mapAttrsToList (
      targetPrefix: entry:
      let
        rendered = spliceLib.spliceDir {
          dir = entry.source;
          prefix = "kroma";
          strict = true;
          keepMarkers = false;
          inherit (entry) filter;
          vars = if entry.vars == { } then cfg.vars else lib.recursiveUpdate cfg.vars entry.vars;
        };
      in
      lib.mapAttrs' (
        relPath: text:
        let
          fullPath = if targetPrefix == "" then relPath else "${targetPrefix}/${relPath}";
        in
        lib.nameValuePair fullPath { text = lib.mkDefault text; }
      ) rendered
    ) entries;
in
{
  key = "kroma-hjem";

  imports = [
    (import ./shared.nix { inherit kromaLib spliceLib; })
    (import ./targets/hjem/gtk.nix { inherit kromaLib; })
    (import ./targets/hjem/qt.nix { inherit kromaLib; })
    (import ./targets/hjem/noctalia.nix { inherit kromaLib; })
    (import ./targets/hjem/foot.nix { inherit kromaLib; })
    (import ./targets/hjem/kitty.nix { inherit kromaLib; })
    (import ./targets/hjem/ghostty.nix { inherit kromaLib; })
    (import ./targets/hjem/alacritty.nix { inherit kromaLib; })
    (import ./targets/hjem/fuzzel.nix { inherit kromaLib; })
    (import ./targets/hjem/btop.nix { inherit kromaLib; })
    (import ./targets/hjem/yazi.nix { inherit kromaLib; })
    (import ./targets/hjem/zed.nix { inherit kromaLib; })
    (import ./targets/hjem/splice.nix)
  ];

  options.kroma.templates = {
    xdgConfigFiles = lib.mkOption {
      type = lib.types.attrsOf templateEntryType;
      default = { };
      description = "Template files using `@kroma:` markers rendered into `xdg.config.files.<name>.text`.";
    };

    xdgConfigDirs = lib.mkOption {
      type = lib.types.attrsOf dirEntryType;
      default = { };
      description = "Template directories using `@kroma:` markers recursively rendered into `xdg.config.files`.";
    };

    files = lib.mkOption {
      type = lib.types.attrsOf templateEntryType;
      default = { };
      description = "Template files using `@kroma:` markers rendered into `files.<name>.text` (`$HOME`-relative).";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf
      (
        cfg.enable
        && cfg.palette != null
        && (cfg.templates.xdgConfigFiles != { } || cfg.templates.xdgConfigDirs != { })
      )
      {
        xdg.config.files = lib.mkMerge (
          (renderDirEntries cfg.templates.xdgConfigDirs)
          ++ [ (renderFileEntries cfg.templates.xdgConfigFiles) ]
        );
      }
    )

    (lib.mkIf (cfg.enable && cfg.palette != null && cfg.templates.files != { }) {
      files = renderFileEntries cfg.templates.files;
    })
  ];
}
