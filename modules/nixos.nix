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

  forwardFont = f: {
    name = lib.mkDefault f.name;
    package = lib.mkDefault f.package;
  };

  forwardedKromaModule = {
    kroma = {
      enable = lib.mkDefault cfg.enable;
      autoEnable = lib.mkDefault cfg.autoEnable;
      name = lib.mkDefault cfg.name;
      polarity = lib.mkDefault cfg.polarity;
      scheme = lib.mkDefault cfg.scheme;
      semantic = lib.mapAttrs (_: lib.mkDefault) cfg.semantic;
      ansi = {
        normal = lib.mapAttrs (_: lib.mkDefault) cfg.ansi.normal;
        bright = lib.mapAttrs (_: lib.mkDefault) cfg.ansi.bright;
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
      # Mirror graphical toolkit auto-enable decisions and avoid duplicating system packages.
      targets = {
        gtk = {
          enable = lib.mkDefault cfg.targets.gtk.enable;
          themePackage = lib.mkDefault (if cfg.targets.gtk.enable then null else pkgs.adw-gtk3);
        };
        qt.enable = lib.mkDefault cfg.targets.qt.enable;
      };
      installPackages = lib.mkDefault false;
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

    (lib.optionalAttrs hasSplice {
      splice.vars.kroma = lib.mkIf (cfg.enable && cfg.palette != null && cfg.targets.splice.enable) (
        lib.mkDefault cfg.vars
      );
    })

    (lib.optionalAttrs hasHjem {
      hjem.extraModules = lib.mkIf (cfg.enable && cfg.hjemIntegration.enable) [
        hjemModule
        forwardedKromaModule
      ];
    })

    (lib.optionalAttrs hasHomeManager {
      home-manager.sharedModules = lib.mkIf (cfg.enable && cfg.homeManagerIntegration.enable) [
        homeManagerModule
        forwardedKromaModule
      ];
    })
  ];
}
