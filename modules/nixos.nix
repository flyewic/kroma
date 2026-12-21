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
  hjemModule = import ./hjem.nix { inherit kromaLib spliceLib; };
  homeManagerModule = import ./home-manager.nix { inherit kromaLib spliceLib; };
  tpl = import ./_templates.nix { inherit spliceLib lib; };

  hasHjem = options ? hjem && options.hjem ? extraModules;
  hasHomeManager = options ? home-manager && options.home-manager ? sharedModules;
  hasSplice = options ? splice && options.splice ? vars;
  hasSessionVars = options ? environment && options.environment ? sessionVariables;
  isPlasma6 =
    options ? services
    && options.services ? desktopManager
    && options.services.desktopManager ? plasma6
    && config.services.desktopManager.plasma6.enable;

  # Forward font names without re-forwarding packages NixOS already installed via fontconfig,
  # so per-user `kroma.fonts.*.package` overrides still install cleanly without duplicating system packages.
  forwardFont =
    f:
    {
      name = lib.mkDefault f.name;
    }
    // lib.optionalAttrs (!cfg.targets.fontconfig.enable) {
      package = lib.mkDefault f.package;
    };

  forwardedKromaModule =
    { config, ... }:
    let
      userCfg = config.kroma;
      sameScheme = userCfg.scheme == cfg.scheme;
    in
    {
      kroma = {
        enable = lib.mkDefault cfg.enable;
      }
      // lib.optionalAttrs cfg.enable {
        autoEnable = lib.mkDefault cfg.autoEnable;
        name = lib.mkDefault cfg.name;
        scheme = lib.mkDefault cfg.scheme;
        # Only forward polarity and scheme-specific overrides when the user kept the NixOS scheme,
        # so per-user `kroma.scheme = lightScheme;` auto-detects polarity cleanly without leaking dark overrides.
        polarity = lib.mkIf sameScheme (lib.mkDefault cfg.polarity);
        semantic = lib.mkIf sameScheme (lib.mapAttrs (_: lib.mkDefault) cfg.semantic);
        ansi = {
          normal = lib.mkIf sameScheme (lib.mapAttrs (_: lib.mkDefault) cfg.ansi.normal);
          bright = lib.mkIf sameScheme (lib.mapAttrs (_: lib.mkDefault) cfg.ansi.bright);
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
          size = lib.mkDefault cfg.cursor.size;
        };
        icons = {
          dark = lib.mkDefault cfg.icons.dark;
          light = lib.mkDefault cfg.icons.light;
        };
        opacity = {
          terminal = lib.mkDefault cfg.opacity.terminal;
          desktop = lib.mkDefault cfg.opacity.desktop;
          popups = lib.mkDefault cfg.opacity.popups;
        };
        # Mirror graphical toolkit auto-enable decisions and avoid duplicating system packages
        # without leaking NixOS `pkgs` into Hjem/HM when NixOS GTK is disabled.
        targets = {
          gtk = {
            enable = lib.mkDefault cfg.targets.gtk.enable;
          }
          // lib.optionalAttrs cfg.targets.gtk.enable {
            themePackage = lib.mkDefault null;
          };
          qt.enable = lib.mkDefault cfg.targets.qt.enable;
        }
        // lib.optionalAttrs isPlasma6 {
          kde.manageKdeglobals = lib.mkDefault false;
        };
      };
    };

  extraPackages = lib.filter (p: p != null) [
    cfg.cursor.package
    cfg.icons.package
  ];
in
{
  key = "kroma-nixos";

  imports = [
    (import ./shared.nix { inherit kromaLib spliceLib; })
    (import ./targets/nixos/console.nix { inherit kromaLib; })
    (import ./targets/nixos/fontconfig.nix)
    (import ./targets/nixos/gtk.nix)
    (import ./targets/nixos/limine.nix { inherit kromaLib; })
    (import ./targets/nixos/qt.nix)
    (import ./targets/nixos/noctalia-greeter.nix { inherit kromaLib; })
  ];

  options.kroma = {
    hjemIntegration.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically inject `kroma.hjemModules.default` and forward system `kroma` settings into `hjem.extraModules` when Hjem is loaded and `kroma.enable` is true.";
    };

    homeManagerIntegration.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Automatically inject `kroma.homeManagerModules.default` and forward system `kroma` settings into `home-manager.sharedModules` when Home Manager is loaded and `kroma.enable` is true.";
    };

    targets.splice.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.autoEnable && hasSplice;
      description = "Expose `config.kroma.vars` as `splice.vars.kroma` when `nix-splice` is loaded on NixOS.";
    };

    templates = {
      etc = lib.mkOption {
        type = lib.types.attrsOf tpl.templateEntryType;
        default = { };
        description = "Template files using `@kroma:` markers rendered into `environment.etc.<name>.source`.";
      };

      etcDirs = lib.mkOption {
        type = lib.types.attrsOf tpl.dirEntryType;
        default = { };
        description = "Template directories using `@kroma:` markers recursively rendered into `environment.etc`.";
      };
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

    (lib.mkIf (cfg.enable && extraPackages != [ ]) {
      environment.systemPackages = extraPackages;
    })

    (lib.mkIf
      (cfg.enable && cfg.palette != null && (cfg.templates.etc != { } || cfg.templates.etcDirs != { }))
      {
        environment.etc = lib.mkMerge (
          (tpl.renderDirEntries pkgs cfg cfg.templates.etcDirs)
          ++ [ (tpl.renderFileEntries pkgs cfg cfg.templates.etc) ]
        );
      }
    )

    (lib.optionalAttrs hasSessionVars {
      environment.sessionVariables = lib.mkIf (cfg.enable && cfg.cursor.name != null) {
        XCURSOR_THEME = lib.mkDefault cfg.cursor.name;
        XCURSOR_SIZE = lib.mkDefault (toString cfg.cursor.size);
      };
    })

    (lib.optionalAttrs hasSplice {
      splice.vars.kroma = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.splice.enable) (
        lib.mkDefault cfg.vars
      );
    })

    # Always inject the Hjem/HM module when integration is enabled (forwarding `kroma.enable`),
    # so disabling `kroma.enable = false` on a host does not break user configs referencing `kroma.*`.
    (lib.optionalAttrs hasHjem {
      hjem.extraModules = lib.mkIf cfg.hjemIntegration.enable [
        hjemModule
        forwardedKromaModule
      ];
    })

    (lib.optionalAttrs hasHomeManager {
      home-manager.sharedModules = lib.mkIf cfg.homeManagerIntegration.enable [
        homeManagerModule
        forwardedKromaModule
      ];
    })
  ];
}
