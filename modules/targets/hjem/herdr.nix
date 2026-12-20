{ kromaLib }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.kroma;
  t = cfg.targets.herdr;
  json = pkgs.formats.json { };
  themeFile = json.generate "kroma-${cfg.name}-herdr.json" (
    kromaLib.targets.mkHerdrTheme cfg.palette
  );
in
{
  options.kroma.targets.herdr.enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Install a copied Herdr theme JSON at `$XDG_CONFIG_HOME/herdr-app/themes/<name>.json`.";
  };

  config = lib.mkIf (cfg.enable && cfg.palette != null && t.enable) {
    # Copy instead of symlinking because herdr-app rejects paths canonicalizing into /nix/store.
    xdg.config.files."herdr-app/themes/${cfg.name}.json" = {
      type = lib.mkDefault "copy";
      permissions = lib.mkDefault "0644";
      source = lib.mkDefault themeFile;
    };
  };
}
