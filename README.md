# kroma

Declarative, composable theming for NixOS, [Hjem](https://github.com/feel-co/hjem) (+ [hjem-rum](https://github.com/snugnug/hjem-rum)), and [Home Manager](https://github.com/nix-community/home-manager), powered by [nix-splice](https://github.com/flyewic/nix-splice).

## Why kroma

- **Hjem + hjem-rum first, Home Manager supported too**: ships `nixosModules.default`, `hjemModules.default`, and `homeManagerModules.default` (`homeModules.default`).
- **Automatic NixOS forwarding**: `nixosModules.default` automatically forwards your theme into `hjem.extraModules` (if Hjem is loaded) and/or `home-manager.sharedModules` (if Home Manager is loaded), with per-user overrides.
- **Base16 + semantic roles**: accepts any Base16 attrset or `.yaml` file (parsed in pure Nix, no IFD), derives WCAG-checked foreground roles and elevated surfaces, and lets you override any semantic token (`surfaceContainer`, `border`, `hover`, etc.).
- **Plays nicely with other tools**: every target auto-enables only when detected and can be toggled off individually; Noctalia `config.toml` management is opt-in so kroma won't fight interactive settings or dynamic templates; `nix-splice` users automatically get `splice.vars.kroma`.
- **Real config templates**: theme any unsupported app using `@kroma:` comment markers in editor-valid config files via `kroma.templates` or `kroma.renderFile`.

## Quick start

### Flake input

```nix
inputs.kroma = {
  url = "github:flyewic/kroma";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

### NixOS + Hjem

```nix
{ inputs, pkgs, ... }:
{
  imports = [ inputs.kroma.nixosModules.default ];

  kroma = {
    enable = true;
    name = "dark-discord";
    polarity = "dark";
    scheme = inputs.kroma.lib.palettes.dark-discord;
    # Or a base16 YAML path:
    # scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

    fonts = {
      monospace = {
        name = "JetBrainsMono Nerd Font";
        package = pkgs.nerd-fonts.jetbrains-mono;
      };
      sizes.terminal = 13;
    };
  };
}
```

When Hjem or Home Manager is imported, `kroma.nixosModules.default` automatically injects the matching user module and forwards your theme config into `hjem.extraModules` (disable with `kroma.hjemIntegration.enable = false`) and/or `home-manager.sharedModules` (disable with `kroma.homeManagerIntegration.enable = false`).

### Standalone Hjem or Home Manager

```nix
{ inputs, ... }:
{
  # Use `hjemModules.default` for Hjem, or `homeManagerModules.default` for Home Manager:
  imports = [ inputs.kroma.hjemModules.default ];

  kroma = {
    enable = true;
    name = "dark-discord";
    scheme = inputs.kroma.lib.palettes.dark-discord;
  };
}
```

### Theme any app with `@kroma:` templates

Keep a valid config file in your repo:

```toml
[appearance]
# @kroma:next active_border = "@kroma:semanticWithHash.accent@"
active_border = "#5197ed"
```

Wire it declaratively:

```nix
kroma.templates.xdgConfigFiles."myapp/config.toml" = ./myapp/config.toml;
```

Or if you already use `nix-splice`, kroma populates `splice.vars.kroma` automatically so `@nixos:kroma.semanticWithHash.accent@` works in your existing spliced files.

### Pure `lib` (for wrappers and standalone tooling)

```nix
let
  palette = inputs.kroma.lib.mkPalette {
    scheme = inputs.kroma.lib.palettes.dark-discord;
    name = "dark-discord";
  };
  zellijTheme = inputs.kroma.lib.targets.mkZellijTheme { inherit palette; };
in
...
```

## Targets

**NixOS (`nixosModules.default`)**:
- `console` (`console.colors`)
- `fontconfig` (`fonts.packages` + `fonts.fontconfig.defaultFonts`)
- `gtk` (`programs.dconf` + `adw-gtk3`, auto-enabled on graphical hosts)
- `limine` (`boot.loader.limine.style` colors, auto-enabled when `boot.loader.limine.enable`)
- `qt` (`qt.enable`, `qt.platformTheme = "qt5ct"` which also enables `qt6ct`, auto-enabled on graphical hosts)
- `noctalia-greeter` (auto-enabled when `services.displayManager.noctalia-greeter.enable`)
- `splice` (auto-populates `splice.vars.kroma` when `nix-splice` is loaded)

**Hjem (`hjemModules.default`) & Home Manager (`homeManagerModules.default` / `homeModules.default`)**:
- `gtk` (GTK3 `adw-gtk3` + GTK4 libadwaita CSS via `xdg.config.files` / `xdg.configFile`, or merges into Hjem `rum.misc.gtk` / Home Manager `gtk` if explicitly enabled)
- `qt` (`qt5ct` + `qt6ct` configs and 21-role Fusion QPalette color schemes; merges into `qt.qt5ctSettings` / `qt.qt6ctSettings` on Home Manager when set)
- `kde` (KDE KColorScheme `color-schemes/<name>.colors` + writable `kdeglobals` for Kate, Haruna, KDE Connect, etc.)
- `noctalia` (Noctalia v5 Format 2 custom palette JSON; opt-in via `enable = true` or `manageConfig = true`)
- `luciole` (Luciole 28-role `$XDG_CONFIG_HOME/luciole/colors.toml`; opt-in via `enable = true`)
- `umbriel` (Umbriel `$XDG_CONFIG_HOME/umbriel/kroma.toml`; opt-in via `enable = true`)
- `foot`, `kitty`, `ghostty`, `alacritty`, `fuzzel`, `starship`, `yazi`, `zed` (auto-enabled on Hjem `rum.programs.<name>.enable` or Home Manager `programs.<name>.enable` / `programs.zed-editor.enable`)
- `btop`, `herdr`, `micro` (opt-in via `enable = true`)
- `splice` (auto-populates `splice.vars.kroma` when `nix-splice` is loaded)

Pure generators in `kroma.lib.targets` also include `mkZellijTheme`, `mkFishColors`, and `mkFzfOpts` for portable `nix-wrapper-modules`.

## Built-in palettes

- `kroma.lib.palettes.dark-discord`
- `kroma.lib.palettes.catppuccin-mocha`
- `kroma.lib.palettes.tokyo-night`
- `kroma.lib.palettes.gruvbox-dark`
- `kroma.lib.palettes.nord`

## Checks

```bash
nix fmt -- --ci
nix flake check
```

## License

Apache-2.0
