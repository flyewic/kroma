{
  lib,
  pkgs,
  kromaLib,
  stubs,
  fixtures,
}:
let
  inherit (fixtures) nixosGraphicalEval nixosHeadlessEval;

  # Feed the real forwarded `hjem.extraModules` into a Hjem eval with a partial per-user semantic override.
  bridgedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubs.stubHjemBase
      stubs.stubRum
      stubs.stubSplice
    ]
    ++ nixosGraphicalEval.config.hjem.extraModules
    ++ [
      {
        kroma.semantic.border = "abcdef";
      }
    ];
  };

  # Per-user scheme override in bridged Hjem must auto-detect light polarity and NOT inherit NixOS dark semantic overrides.
  bridgedHjemSchemeOverrideEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubs.stubHjemBase
    ]
    ++ nixosGraphicalEval.config.hjem.extraModules
    ++ [
      {
        kroma.scheme = fixtures.lightScheme;
      }
    ];
  };

  # Disabled kroma on NixOS still exposes kroma options to Hjem/HM cleanly with enable = false.
  nixosDisabledEval = fixtures.evalNixos [
    {
      kroma.enable = false;
    }
  ];

  disabledBridgedHjemEval = lib.evalModules {
    specialArgs = { inherit pkgs; };
    modules = [
      stubs.stubHjemBase
    ]
    ++ nixosDisabledEval.config.hjem.extraModules
    ++ [
      {
        kroma.targets.btop.enable = true;
      }
    ];
  };

  nixosNoIntegrationEval = fixtures.evalNixos [
    {
      kroma = {
        enable = true;
        scheme = kromaLib.palettes.dark-discord;
        hjemIntegration.enable = false;
        homeManagerIntegration.enable = false;
      };
    }
  ];
in
{
  testNixosGraphicalHeadlessDisabledAndBridge = {
    expr = {
      consoleCount = builtins.length nixosGraphicalEval.config.console.colors;
      dconfGraphical = nixosGraphicalEval.config.programs.dconf.enable;
      dconfDarkScheme =
        (builtins.head nixosGraphicalEval.config.programs.dconf.profiles.user.databases)
        .settings."org/gnome/desktop/interface".color-scheme;
      xcursorEnv = nixosGraphicalEval.config.environment.sessionVariables.XCURSOR_THEME;
      fontconfigOrderPreservesFallback =
        nixosGraphicalEval.config.fonts.fontconfig.defaultFonts.monospace;
      qtGraphical = nixosGraphicalEval.config.qt.enable;
      greeterPrimaryOverride =
        nixosGraphicalEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.primary;
      greeterSiblingKept =
        nixosGraphicalEval.config.services.displayManager.noctalia-greeter.settings.appearance.palette.surface_variant;
      limineBackdrop = nixosGraphicalEval.config.boot.loader.limine.style.backdrop;
      limineBg = nixosGraphicalEval.config.boot.loader.limine.style.graphicalTerminal.background;
      limineBrandingOverride = nixosGraphicalEval.config.boot.loader.limine.style.interface.brandingColor;
      limineHelpKept = nixosGraphicalEval.config.boot.loader.limine.style.interface.helpColor;
      limineHeadlessOff = !nixosHeadlessEval.config.kroma.targets.limine.enable;
      etcRendered = nixosGraphicalEval.config.environment.etc."kroma-test.toml".source.text;
      # End-to-end bridge: user override on `semantic.border` must keep NixOS `semantic.accent` and `ansi.normal.red`.
      bridgedBorder = bridgedHjemEval.config.kroma.palette.semantic.border;
      bridgedAccentKept = bridgedHjemEval.config.kroma.palette.semantic.accent;
      bridgedAnsiKept = bridgedHjemEval.config.kroma.palette.ansi.normal.red;
      bridgedThemePkgDeduped = bridgedHjemEval.config.kroma.targets.gtk.themePackage == null;
      # Per-user scheme override must auto-detect light polarity and NOT inherit NixOS dark semantic overrides.
      bridgedSchemeOverridePolarity = bridgedHjemSchemeOverrideEval.config.kroma.polarity;
      bridgedSchemeOverrideAccent = bridgedHjemSchemeOverrideEval.config.kroma.palette.semantic.accent;
      # Headless host must not enable GTK/Qt.
      headlessGtkOff = !nixosHeadlessEval.config.kroma.targets.gtk.enable;
      headlessQtOff = !nixosHeadlessEval.config.kroma.targets.qt.enable;
      headlessDconfOff = !nixosHeadlessEval.config.programs.dconf.enable;
      # Disabled kroma on NixOS still keeps user `kroma.*` options valid (with enable = false).
      disabledBridgedClean =
        !disabledBridgedHjemEval.config.kroma.enable
        && disabledBridgedHjemEval.config.xdg.config.files == { };
      # Explicit integration opt-out leaves extraModules/sharedModules empty.
      noIntegrationBridgeEmpty = nixosNoIntegrationEval.config.hjem.extraModules == [ ];
      noIntegrationHmBridgeEmpty = nixosNoIntegrationEval.config.home-manager.sharedModules == [ ];
    };
    expected = {
      consoleCount = 16;
      dconfGraphical = true;
      dconfDarkScheme = "prefer-dark";
      xcursorEnv = "Bibata-Modern-Classic";
      fontconfigOrderPreservesFallback = [
        "JetBrainsMono Nerd Font"
        "Symbols Nerd Font"
      ];
      qtGraphical = true;
      greeterPrimaryOverride = "#ff0000";
      greeterSiblingKept = "#1d1d21";
      limineBackdrop = "141417";
      limineBg = "50141417";
      limineBrandingOverride = "ff0000";
      limineHelpKept = "84848c";
      limineHeadlessOff = true;
      etcRendered = fixtures.expectedCustomToml;
      bridgedBorder = "abcdef";
      bridgedAccentKept = "5197ed";
      bridgedAnsiKept = "cb7676";
      bridgedThemePkgDeduped = true;
      bridgedSchemeOverridePolarity = "light";
      bridgedSchemeOverrideAccent = "076678";
      headlessGtkOff = true;
      headlessQtOff = true;
      headlessDconfOff = true;
      disabledBridgedClean = true;
      noIntegrationBridgeEmpty = true;
      noIntegrationHmBridgeEmpty = true;
    };
  };
}
