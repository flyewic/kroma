{ kromaLib, spliceLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.kroma;
  hjemModule = import ./hjem.nix { inherit kromaLib spliceLib; };

  renderTemplateEntries =
    entries:
    lib.mapAttrs (
      _: entry:
      let
        src = if builtins.isAttrs entry then entry.source else entry;
        extraVars = if builtins.isAttrs entry then entry.vars or { } else { };
      in
      {
        text = if extraVars == { } then cfg.renderFile src else cfg.renderFileWith extraVars src;
      }
    ) entries;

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

  forwardFont = f: {
    name = lib.mkDefault f.name;
    package = lib.mkDefault f.package;
  };
in
{
  key = "kroma-nixos";

  imports = [
    (import ./shared.nix { inherit kromaLib spliceLib; })
    (import ./targets/nixos/console.nix { inherit kromaLib; })
    (import ./targets/nixos/fontconfig.nix)
    (import ./targets/nixos/gtk.nix)
    (import ./targets/nixos/qt.nix)
    (import ./targets/nixos/noctalia-greeter.nix { inherit kromaLib; })
  ];

  options.kroma = {
    hjemIntegration.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically inject `kroma.hjemModules.default` and forward system `kroma` settings into `hjem.extraModules` when Hjem is loaded.";
    };

    templates.etc = lib.mkOption {
      type = lib.types.attrsOf templateEntryType;
      default = { };
      description = "Template files using `@kroma:` markers rendered into `environment.etc.<name>.text`.";
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.enable || cfg.scheme != null;
          message = "kroma.enable is true, but kroma.scheme is null. Set kroma.scheme to a base16 attrset (e.g. kroma.lib.palettes.dark-discord) or YAML path.";
        }
      ];
    }

    (lib.mkIf (cfg.enable && cfg.palette != null && cfg.templates.etc != { }) {
      environment.etc = renderTemplateEntries cfg.templates.etc;
    })

    (lib.optionalAttrs (options ? splice) {
      splice.vars.kroma = lib.mkIf (cfg.enable && cfg.palette != null) (lib.mkDefault cfg.vars);
    })

    (lib.optionalAttrs (options ? hjem) {
      hjem.extraModules = lib.mkIf cfg.hjemIntegration.enable [
        hjemModule
        {
          kroma = {
            enable = lib.mkDefault cfg.enable;
            autoEnable = lib.mkDefault cfg.autoEnable;
            name = lib.mkDefault cfg.name;
            polarity = lib.mkDefault cfg.polarity;
            scheme = lib.mkDefault cfg.scheme;
            semantic = lib.mkDefault cfg.semantic;
            ansi = {
              normal = lib.mkDefault cfg.ansi.normal;
              bright = lib.mkDefault cfg.ansi.bright;
            };
            fonts = {
              monospace = forwardFont cfg.fonts.monospace;
              sansSerif = forwardFont cfg.fonts.sansSerif;
              serif = forwardFont cfg.fonts.serif;
              emoji = forwardFont cfg.fonts.emoji;
              sizes = {
                terminal = lib.mkDefault cfg.fonts.sizes.terminal;
                applications = lib.mkDefault cfg.fonts.sizes.applications;
                desktop = lib.mkDefault cfg.fonts.sizes.desktop;
                popups = lib.mkDefault cfg.fonts.sizes.popups;
              };
            };
            cursor = {
              name = lib.mkDefault cfg.cursor.name;
              package = lib.mkDefault cfg.cursor.package;
              size = lib.mkDefault cfg.cursor.size;
            };
            icons = {
              dark = lib.mkDefault cfg.icons.dark;
              light = lib.mkDefault cfg.icons.light;
              package = lib.mkDefault cfg.icons.package;
            };
            opacity = {
              terminal = lib.mkDefault cfg.opacity.terminal;
              desktop = lib.mkDefault cfg.opacity.desktop;
              popups = lib.mkDefault cfg.opacity.popups;
            };
          };
        }
      ];
    })
  ];
}
