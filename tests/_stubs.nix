{ lib, pkgs }:
let
  # Strict file submodule matching real feel-co/hjem and Home Manager `file-type.nix`:
  # `source` has no default and `.text` derives `.source = lib.mkDefault ...` (priority 1000).
  mkFileSubmodule =
    {
      name,
      extraOptions ? { },
    }:
    lib.types.submodule (
      { config, ... }:
      {
        options = {
          source = lib.mkOption {
            type = lib.types.path;
          };
          text = lib.mkOption {
            type = lib.types.nullOr lib.types.lines;
            default = null;
          };
        }
        // extraOptions;
        config = lib.mkIf (config.text != null) {
          source = lib.mkDefault (pkgs.writeText name config.text);
        };
      }
    );

  hjemFileSubmodule = mkFileSubmodule {
    name = "hjem-text";
    extraOptions = {
      type = lib.mkOption {
        type = lib.types.str;
        default = "symlink";
      };
      permissions = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
    };
  };

  hmFileSubmodule = mkFileSubmodule { name = "hm-text"; };

  anyAttrsOpt = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = { };
  };

  nestedAttrsOpt = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.anything);
    default = { };
  };

  anyListOpt = lib.mkOption {
    type = lib.types.listOf lib.types.anything;
    default = [ ];
  };

  mkProgramStub =
    name: extra:
    {
      enable = lib.mkEnableOption name;
    }
    // extra;

  stubHjemBase = {
    options = {
      assertions = anyListOpt;
      packages = anyListOpt;
      xdg.config.files = lib.mkOption {
        type = lib.types.attrsOf hjemFileSubmodule;
        default = { };
      };
      xdg.data.files = lib.mkOption {
        type = lib.types.attrsOf hjemFileSubmodule;
        default = { };
      };
      files = lib.mkOption {
        type = lib.types.attrsOf hjemFileSubmodule;
        default = { };
      };
    };
  };

  stubRum = {
    options.rum = {
      misc.gtk = {
        enable = lib.mkEnableOption "gtk";
        packages = anyListOpt;
        settings = anyAttrsOpt;
        css = {
          gtk3 = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
          gtk4 = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
      };
      programs = {
        foot = mkProgramStub "foot" { settings = nestedAttrsOpt; };
        kitty = mkProgramStub "kitty" { settings = anyAttrsOpt; };
        ghostty = mkProgramStub "ghostty" {
          themes = nestedAttrsOpt;
          settings = anyAttrsOpt;
        };
        alacritty = mkProgramStub "alacritty" { settings = anyAttrsOpt; };
        fuzzel = mkProgramStub "fuzzel" { settings = nestedAttrsOpt; };
        yazi = mkProgramStub "yazi" { theme = anyAttrsOpt; };
        zed = mkProgramStub "zed" {
          themes = anyAttrsOpt;
          settings = anyAttrsOpt;
        };
        starship = mkProgramStub "starship" { settings = anyAttrsOpt; };
      };
    };
  };

  stubSplice = {
    options.splice.vars = anyAttrsOpt;
  };

  stubNixosBase = {
    options = {
      assertions = anyListOpt;
      console.colors = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
      };
      environment = {
        etc = nestedAttrsOpt;
        sessionVariables = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
        };
        systemPackages = anyListOpt;
      };
      fonts = {
        packages = anyListOpt;
        fontconfig.defaultFonts = lib.mkOption {
          type = lib.types.attrsOf (lib.types.listOf lib.types.str);
          default = { };
        };
      };
      programs.dconf = {
        enable = lib.mkEnableOption "dconf";
        profiles = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options.databases = anyListOpt;
            }
          );
          default = { };
        };
      };
      qt = {
        enable = lib.mkEnableOption "qt";
        platformTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
      };
      xdg.portal.enable = lib.mkEnableOption "xdg portal";
      boot.loader.limine = {
        enable = lib.mkEnableOption "limine";
        style = {
          backdrop = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
          };
          interface = anyAttrsOpt;
          graphicalTerminal = anyAttrsOpt;
        };
      };
      services = {
        xserver.enable = lib.mkEnableOption "xserver";
        greetd.enable = lib.mkEnableOption "greetd";
        displayManager = {
          enable = lib.mkEnableOption "displayManager";
          noctalia-greeter = {
            enable = lib.mkEnableOption "noctalia-greeter";
            settings.appearance = anyAttrsOpt;
          };
        };
      };
      hjem.extraModules = lib.mkOption {
        type = lib.types.listOf lib.types.deferredModule;
        default = [ ];
      };
      home-manager.sharedModules = lib.mkOption {
        type = lib.types.listOf lib.types.deferredModule;
        default = [ ];
      };
    };
  };

  stubHomeManager = {
    options = {
      assertions = anyListOpt;
      home = {
        packages = anyListOpt;
        activation = anyAttrsOpt;
        file = lib.mkOption {
          type = lib.types.attrsOf hmFileSubmodule;
          default = { };
        };
      };
      xdg = {
        configHome = lib.mkOption {
          type = lib.types.str;
          default = "/home/test/.config";
        };
        configFile = lib.mkOption {
          type = lib.types.attrsOf hmFileSubmodule;
          default = { };
        };
        dataFile = lib.mkOption {
          type = lib.types.attrsOf hmFileSubmodule;
          default = { };
        };
      };
      gtk = {
        enable = lib.mkEnableOption "gtk";
        theme = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        colorScheme = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
        font = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        iconTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        cursorTheme = lib.mkOption {
          type = lib.types.nullOr lib.types.anything;
          default = null;
        };
        gtk3 = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          theme = lib.mkOption {
            type = lib.types.nullOr lib.types.anything;
            default = null;
          };
          extraConfig = anyAttrsOpt;
          extraCss = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
        gtk4 = {
          enable = lib.mkOption {
            type = lib.types.bool;
            default = true;
          };
          extraConfig = anyAttrsOpt;
          extraCss = lib.mkOption {
            type = lib.types.lines;
            default = "";
          };
        };
      };
      qt = {
        enable = lib.mkEnableOption "qt";
        qt5ctSettings = lib.mkOption {
          type = lib.types.nullOr (lib.types.attrsOf (lib.types.attrsOf lib.types.anything));
          default = null;
        };
        qt6ctSettings = lib.mkOption {
          type = lib.types.nullOr (lib.types.attrsOf (lib.types.attrsOf lib.types.anything));
          default = null;
        };
      };
      programs = {
        foot = mkProgramStub "foot" { settings = nestedAttrsOpt; };
        kitty = mkProgramStub "kitty" {
          font = lib.mkOption {
            type = lib.types.nullOr (lib.types.attrsOf lib.types.anything);
            default = null;
          };
          settings = anyAttrsOpt;
        };
        ghostty = mkProgramStub "ghostty" {
          themes = nestedAttrsOpt;
          settings = anyAttrsOpt;
        };
        alacritty = mkProgramStub "alacritty" { settings = anyAttrsOpt; };
        fuzzel = mkProgramStub "fuzzel" { settings = nestedAttrsOpt; };
        starship = mkProgramStub "starship" { settings = anyAttrsOpt; };
        yazi = mkProgramStub "yazi" { theme = anyAttrsOpt; };
        zed-editor = mkProgramStub "zed-editor" {
          themes = anyAttrsOpt;
          userSettings = anyAttrsOpt;
        };
        btop = mkProgramStub "btop" { settings = anyAttrsOpt; };
        micro = mkProgramStub "micro" { settings = anyAttrsOpt; };
      };
      dconf.settings = nestedAttrsOpt;
    };
  };
in
{
  inherit
    mkFileSubmodule
    mkProgramStub
    stubHjemBase
    stubRum
    stubSplice
    stubNixosBase
    stubHomeManager
    ;
}
