{ kromaLib }:
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  commonGtk = import ../_common/gtk.nix;
  cfg = config.kroma;
  t = cfg.targets.gtk;
  hasRumGtk = options ? rum && options.rum ? misc && options.rum.misc ? gtk;
  useRumGtk = hasRumGtk && config.rum.misc.gtk.enable;

  core = commonGtk.mkCore {
    inherit
      kromaLib
      lib
      pkgs
      cfg
      t
      ;
  };
  extraPackages = lib.optional (t.themePackage != null) t.themePackage;
  copyEntry = source: {
    source = lib.mkDefault source;
    type = lib.mkDefault "copy";
    permissions = lib.mkDefault "0644";
  };
  enabled = cfg.enable && cfg.palette != null && t.enable;
in
{
  options.kroma.targets.gtk = commonGtk.mkOptions {
    inherit lib pkgs;
    enableDefault = cfg.autoEnable;
    enableDescription = "Theme GTK3 (adw-gtk3) and GTK4 (libadwaita) via `xdg.config.files` (or merges into `rum.misc.gtk` if you explicitly enabled it).";
  };

  config = lib.mkMerge [
    # Only merge into `rum.misc.gtk` when the user explicitly enabled it.
    # Auto-enabling `rum.misc.gtk` would export `GTK_THEME=adw-gtk3-dark`, which bypasses
    # libadwaita's built-in GTK4 stylesheet and breaks `@define-color accent_bg_color`.
    (lib.optionalAttrs hasRumGtk {
      rum.misc.gtk = lib.mkIf (enabled && useRumGtk) {
        packages = extraPackages;
        settings = lib.mapAttrs (_: lib.mkDefault) core.rawSettings;
        css = {
          gtk3 = lib.mkOrder 600 core.gtkCss;
          gtk4 = lib.mkOrder 600 core.gtkCss;
        };
      };
    })

    (lib.mkIf (enabled && !useRumGtk) {
      packages = extraPackages;
      # Copy instead of symlinking into /nix/store so Flatpak sandboxes with
      # `xdg-config/gtk-{3,4}.0:ro` can read these files without broken store symlinks.
      xdg.config.files = {
        "gtk-3.0/gtk.css" = copyEntry core.gtkCssFile;
        "gtk-4.0/gtk.css" = copyEntry core.gtkCssFile;
        "gtk-3.0/settings.ini" = copyEntry core.settingsIniFile;
        "gtk-4.0/settings.ini" = copyEntry core.settingsIniFile;
      };
    })
  ];
}
