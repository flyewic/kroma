# Shared `@kroma:` template option types and renderers for NixOS, Hjem, and Home Manager modules.
{ spliceLib, lib }:
let
  mkEntrySubmodule =
    {
      sourceDesc,
      extraOptions ? { },
    }:
    lib.types.submodule {
      options = {
        source = lib.mkOption {
          type = lib.types.path;
          description = sourceDesc;
        };
        vars = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = "Extra variables merged over `config.kroma.vars`.";
        };
        strict = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Fail evaluation when a non-optional `@kroma:` token is missing.";
        };
        keepMarkers = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "Preserve `@kroma:` comment markers in the rendered output.";
        };
      }
      // extraOptions;
    };

  templateEntryType =
    lib.types.coercedTo lib.types.path (source: { inherit source; })
      (mkEntrySubmodule {
        sourceDesc = "Path to a `@kroma:` template file.";
      });

  dirEntryType = lib.types.coercedTo lib.types.path (source: { inherit source; }) (mkEntrySubmodule {
    sourceDesc = "Path to a directory of `@kroma:` template files.";
    extraOptions.filter = lib.mkOption {
      type = lib.types.functionTo lib.types.bool;
      default = _relPath: true;
      description = "Predicate on relative paths to include.";
    };
  });

  resolveVars =
    cfg: entry: if entry.vars == { } then cfg.vars else lib.recursiveUpdate cfg.vars entry.vars;

  sanitizeName = name: builtins.replaceStrings [ "/" " " ] [ "-" "_" ] name;

  renderFileEntries =
    pkgs: cfg: entries:
    lib.mapAttrs (name: entry: {
      source = pkgs.writeText "kroma-${sanitizeName name}" (
        spliceLib.spliceFile {
          path = entry.source;
          prefix = "kroma";
          inherit (entry) strict keepMarkers;
          vars = resolveVars cfg entry;
        }
      );
    }) entries;

  # Emits `{ source = lib.mkOverride 1100 (pkgs.writeText ...); }` per file so explicit file entries
  # override directory entries cleanly while equal-priority directory collisions fail evaluation
  # instead of silently concatenating `lines`.
  renderDirEntries =
    pkgs: cfg: entries:
    lib.mapAttrsToList (
      targetPrefix: entry:
      let
        rendered = spliceLib.spliceDir {
          dir = entry.source;
          prefix = "kroma";
          inherit (entry) filter strict keepMarkers;
          vars = resolveVars cfg entry;
        };
      in
      lib.mapAttrs' (
        relPath: text:
        let
          fullPath = if targetPrefix == "" then relPath else "${targetPrefix}/${relPath}";
        in
        lib.nameValuePair fullPath {
          source = lib.mkOverride 1100 (pkgs.writeText "kroma-${sanitizeName fullPath}" text);
        }
      ) rendered
    ) entries;
in
{
  inherit
    templateEntryType
    dirEntryType
    renderFileEntries
    renderDirEntries
    ;
}
