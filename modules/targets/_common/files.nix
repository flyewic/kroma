{
  kromaLib,
  backend,
}:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonLib = import ./lib.nix;
  isHm = backend == "home-manager";
  cfg = config.kroma;
  t = cfg.targets;

  json = pkgs.formats.json { };
  toml = pkgs.formats.toml { };
  yaml = pkgs.formats.yaml { };

  mkSource = if isHm then lib.mkOverride 1100 else lib.mkDefault;
  hasProg = name: isHm && options ? programs && options.programs ? ${name};
  progEnabled = name: hasProg name && config.programs.${name}.enable;
  hasHomeActivation = isHm && options ? home && options.home ? activation;
  mkWritableCopy = commonLib.mkHmWritableCopy {
    inherit
      config
      lib
      options
      pkgs
      ;
  };

  noctaliaPalette = kromaLib.targets.mkNoctaliaPalette cfg.palette;
  noctaliaPaletteFile = json.generate "${cfg.name}.json" noctaliaPalette;
  noctaliaConfig = lib.recursiveUpdate {
    theme = {
      mode = cfg.polarity;
      shell_mode = "follow";
      source = "custom";
      custom_palette = cfg.name;
      templates = {
        enable_builtin_templates = false;
        enable_community_templates = false;
      };
    };
  } t.noctalia.extraConfig;

  luciolePaletteFile = toml.generate "kroma-${cfg.name}-luciole.toml" (
    kromaLib.targets.mkLuciolePalette cfg.palette
  );
  umbrielThemeFile = pkgs.writeText "kroma-${cfg.name}-umbriel.toml" (
    kromaLib.targets.mkUmbrielTheme cfg.palette
  );
  btopThemeFile = pkgs.writeText "kroma-${cfg.name}-btop.theme" (
    kromaLib.targets.mkBtopTheme {
      inherit (cfg) palette;
      opacity = cfg.opacity.terminal;
    }
  );
  herdrThemeFile = json.generate "kroma-${cfg.name}-herdr.json" (
    kromaLib.targets.mkHerdrTheme cfg.palette
  );
  microSchemeFile = pkgs.writeText "kroma-${cfg.name}.micro" (
    kromaLib.targets.mkMicroColorscheme cfg.palette
  );
  opencodeThemeFile = json.generate "kroma-${cfg.name}-opencode.json" (
    kromaLib.targets.mkOpencodeTheme cfg.palette
  );
  lazygitThemeFile = yaml.generate "kroma-${cfg.name}-lazygit.yml" (
    kromaLib.targets.mkLazygitTheme cfg.palette
  );
  batThemeFile = pkgs.writeText "kroma-${cfg.name}-bat.tmTheme" (
    kromaLib.targets.mkBatTheme {
      inherit (cfg) palette;
      name = cfg.palette.name;
    }
  );
  discordThemeFile = pkgs.writeText "kroma-${cfg.name}-discord.css" (
    kromaLib.targets.mkDiscordCss {
      inherit (cfg) palette;
      name = cfg.palette.name;
    }
  );
  telegramThemeFile = pkgs.writeText "kroma-${cfg.name}-telegram.tdesktop-theme" (
    kromaLib.targets.mkTelegramTheme {
      inherit (cfg) palette;
      name = cfg.palette.name;
    }
  );
  steamThemeFile = pkgs.writeText "kroma-${cfg.name}-steam.css" (
    kromaLib.targets.mkSteamCss cfg.palette
  );
  zenChromeFile = pkgs.writeText "kroma-${cfg.name}-zen-userChrome.css" (
    kromaLib.targets.mkZenUserChrome {
      inherit (cfg) palette;
      name = cfg.palette.name;
    }
  );
  zenContentFile = pkgs.writeText "kroma-${cfg.name}-zen-userContent.css" (
    kromaLib.targets.mkZenUserContent {
      inherit (cfg) palette;
      name = cfg.palette.name;
    }
  );

  xdgConfigEntries =
    lib.optionalAttrs t.noctalia.enable (
      {
        "noctalia/palettes/${cfg.name}.json" = {
          source = mkSource noctaliaPaletteFile;
        }
        // lib.optionalAttrs (!isHm) {
          type = lib.mkDefault "copy";
        };
      }
      // lib.optionalAttrs t.noctalia.manageConfig {
        "noctalia/config.toml".source = mkSource (toml.generate "noctalia-config.toml" noctaliaConfig);
      }
    )
    // lib.optionalAttrs t.luciole.enable {
      "luciole/colors.toml".source = mkSource luciolePaletteFile;
    }
    // lib.optionalAttrs t.umbriel.enable {
      "umbriel/${t.umbriel.fileName}".source = mkSource umbrielThemeFile;
    }
    // lib.optionalAttrs t.btop.enable {
      "btop/themes/${cfg.name}.theme".source = mkSource btopThemeFile;
    }
    // lib.optionalAttrs (t.herdr.enable && !hasHomeActivation) {
      "herdr-app/themes/${cfg.name}.json" = {
        source = mkSource herdrThemeFile;
      }
      // lib.optionalAttrs (!isHm) {
        type = lib.mkDefault "copy";
        permissions = lib.mkDefault "0644";
      };
    }
    // lib.optionalAttrs t.micro.enable {
      "micro/colorschemes/${cfg.name}.micro".source = mkSource microSchemeFile;
    }
    // lib.optionalAttrs t.opencode.enable {
      "opencode/themes/${cfg.name}.json".source = mkSource opencodeThemeFile;
    }
    // lib.optionalAttrs t.lazygit.enable {
      "lazygit/config.yml".source = mkSource lazygitThemeFile;
    }
    // lib.optionalAttrs t.bat.enable {
      "bat/themes/${cfg.name}.tmTheme".source = mkSource batThemeFile;
    }
    // lib.optionalAttrs t.discord.enable (
      builtins.listToAttrs (
        map (dir: {
          name = "${dir}/${cfg.name}.css";
          value.source = mkSource discordThemeFile;
        }) t.discord.paths
      )
    )
    // lib.optionalAttrs t.telegram.enable {
      "telegram/themes/${cfg.name}.tdesktop-theme".source = mkSource telegramThemeFile;
    }
    // lib.optionalAttrs t.steam.enable {
      ${t.steam.path}.source = mkSource steamThemeFile;
    }
    // lib.optionalAttrs (t.zen.enable && t.zen.profileDir == null) {
      "kroma/zen/userChrome.css".source = mkSource zenChromeFile;
      "kroma/zen/userContent.css".source = mkSource zenContentFile;
    };

  homeFileEntries = lib.optionalAttrs (t.zen.enable && t.zen.profileDir != null) {
    "${t.zen.profileDir}/chrome/userChrome.css".source = mkSource zenChromeFile;
    "${t.zen.profileDir}/chrome/userContent.css".source = mkSource zenContentFile;
  };

  enabled = cfg.enable && cfg.palette != null;
in
{
  options.kroma.targets = {
    noctalia = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = t.noctalia.manageConfig;
        description = "Install a Noctalia v5 Format 2 custom palette JSON at `$XDG_CONFIG_HOME/noctalia/palettes/<name>.json`. Opt-in unless `manageConfig = true`, so non-Noctalia desktops stay untouched.";
      };
      manageConfig = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Also write `$XDG_CONFIG_HOME/noctalia/config.toml` selecting this custom palette. Off by default so kroma never clobbers your Noctalia config.";
      };
      extraConfig = lib.mkOption {
        inherit (toml) type;
        default = { };
        description = "Extra TOML settings merged into `noctalia/config.toml` when `manageConfig = true`.";
      };
      palette = lib.mkOption {
        type = lib.types.raw;
        readOnly = true;
        description = "Generated Noctalia Format 2 palette attrset.";
      };
      paletteFile = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        readOnly = true;
        description = "Generated Noctalia Format 2 palette JSON derivation (usable in `restartTriggers`).";
      };
    };

    luciole = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Install a Luciole 28-role color palette at `$XDG_CONFIG_HOME/luciole/colors.toml`.";
      };
      paletteFile = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        readOnly = true;
        description = "Generated Luciole `colors.toml` derivation.";
      };
    };

    umbriel = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Write Umbriel colors to `$XDG_CONFIG_HOME/umbriel/<fileName>` (include via `[include.optional] files = [\"kroma.toml\"]`).";
      };
      fileName = lib.mkOption {
        type = lib.types.str;
        default = "kroma.toml";
        description = "Filename under `$XDG_CONFIG_HOME/umbriel/` to write the generated theme to.";
      };
      themeFile = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        readOnly = true;
        description = "Generated Umbriel theme TOML derivation (usable in `reloadTriggers`).";
      };
    };

    btop.enable = lib.mkOption {
      type = lib.types.bool;
      default = isHm && cfg.autoEnable && progEnabled "btop";
      description =
        if isHm then
          "Install a btop theme at `$XDG_CONFIG_HOME/btop/themes/<name>.theme` and select it when `programs.btop.enable` is true."
        else
          "Install a btop theme at `$XDG_CONFIG_HOME/btop/themes/<name>.theme`. Opt-in because Hjem cannot detect whether btop is installed.";
    };

    herdr.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a copied Herdr theme JSON at `$XDG_CONFIG_HOME/herdr-app/themes/<name>.json`.";
    };

    micro.enable = lib.mkOption {
      type = lib.types.bool;
      default = isHm && cfg.autoEnable && progEnabled "micro";
      description =
        if isHm then
          "Install a Micro colorscheme at `$XDG_CONFIG_HOME/micro/colorschemes/<name>.micro` and select it when `programs.micro.enable` is true."
        else
          "Install a Micro editor colorscheme at `$XDG_CONFIG_HOME/micro/colorschemes/<name>.micro`.";
    };

    opencode.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install an OpenCode theme JSON at `$XDG_CONFIG_HOME/opencode/themes/<name>.json`.";
    };

    lazygit.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a Lazygit theme config at `$XDG_CONFIG_HOME/lazygit/config.yml`.";
    };

    bat.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a bat TextMate theme at `$XDG_CONFIG_HOME/bat/themes/<name>.tmTheme`.";
    };

    discord = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Install a self-contained Discord / GoofCord / Vesktop CSS theme.";
      };
      paths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ "goofcord/themes" ];
        description = "Relative `$XDG_CONFIG_HOME` theme directories to install `<name>.css` into.";
      };
    };

    telegram.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Install a Telegram Desktop theme at `$XDG_CONFIG_HOME/telegram/themes/<name>.tdesktop-theme`.";
    };

    steam = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Install a Steam CSS theme (Adwaita-for-Steam / Millennium color variables).";
      };
      path = lib.mkOption {
        type = lib.types.str;
        default = "kroma/steam.css";
        description = "Relative `$XDG_CONFIG_HOME` path for the rendered Steam CSS file.";
      };
    };

    zen = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Install Zen Browser `userChrome.css` and `userContent.css` themes.";
      };
      profileDir = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Optional `$HOME`-relative Zen profile directory (e.g. `.var/app/app.zen_browser.zen/.zen/<profile>`). When null, installs under `$XDG_CONFIG_HOME/kroma/zen/`.";
      };
    };
  };

  config = lib.mkMerge (
    [
      {
        kroma.targets = {
          noctalia = {
            palette = if cfg.palette != null then noctaliaPalette else null;
            paletteFile = if cfg.palette != null then noctaliaPaletteFile else null;
          };
          luciole.paletteFile = if cfg.palette != null then luciolePaletteFile else null;
          umbriel.themeFile = if cfg.palette != null then umbrielThemeFile else null;
        };
      }
    ]
    ++ lib.optionals isHm [
      (lib.mkIf (enabled && xdgConfigEntries != { }) {
        xdg.configFile = xdgConfigEntries;
      })
      (lib.mkIf (enabled && homeFileEntries != { }) {
        home.file = homeFileEntries;
      })
      # Copy Herdr's theme as a regular 0644 file because herdr-app rejects symlinks
      # whose canonical path points into /nix/store.
      (lib.optionalAttrs hasHomeActivation {
        home.activation = lib.mkIf (enabled && t.herdr.enable) {
          kromaHerdrTheme = mkWritableCopy {
            relPath = "herdr-app/themes/${cfg.name}.json";
            source = herdrThemeFile;
          };
        };
      })
    ]
    ++ lib.optionals (!isHm) [
      (lib.mkIf (enabled && xdgConfigEntries != { }) {
        xdg.config.files = xdgConfigEntries;
      })
      (lib.mkIf (enabled && homeFileEntries != { }) {
        files = homeFileEntries;
      })
    ]
  );
}
