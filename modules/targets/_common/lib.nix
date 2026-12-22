{
  # Convert pt sizes to px at 96 DPI (96 / 72 = 4 / 3).
  ptToPx = pt: builtins.floor (pt * 4.0 / 3.0 + 0.5);

  # Ghostty scales pt at 96 DPI on Linux and 72 DPI on macOS.
  ghosttyFontSize =
    pkgs: cfg:
    if pkgs.stdenv.hostPlatform.isDarwin then
      builtins.floor (cfg.fonts.sizes.terminal * 4.0 / 3.0 + 0.5)
    else
      cfg.fonts.sizes.terminal;

  # Detect whether a NixOS host has any graphical session / display manager enabled.
  isGraphical =
    options: config:
    (options ? xdg && options.xdg ? portal && config.xdg.portal.enable)
    || (options ? services && options.services ? xserver && config.services.xserver.enable)
    || (
      options ? services
      && options.services ? displayManager
      && options.services.displayManager ? enable
      && config.services.displayManager.enable
    )
    || (
      options ? services
      && options.services ? displayManager
      && options.services.displayManager ? noctalia-greeter
      && config.services.displayManager.noctalia-greeter.enable
    )
    || (options ? services && options.services ? greetd && config.services.greetd.enable);

  # Home Manager activation helper that writes a store file as a writable 0644 copy
  # under `$XDG_CONFIG_HOME/<relPath>`, replacing any pre-existing symlink.
  mkHmWritableCopy =
    {
      config,
      lib,
      options,
      pkgs,
    }:
    {
      relPath,
      source,
    }:
    let
      configHomeExpr =
        if options ? xdg && options.xdg ? configHome then
          lib.escapeShellArg config.xdg.configHome
        else
          ''"''${XDG_CONFIG_HOME:-$HOME/.config}"'';
      script = ''
        target=${configHomeExpr}/${lib.escapeShellArg relPath}
        if [ -L "$target" ]; then
          run ${pkgs.coreutils}/bin/rm -f "$target"
        fi
        run ${pkgs.coreutils}/bin/install -Dm0644 ${lib.escapeShellArg source} "$target"
      '';
    in
    if lib ? hm && lib.hm ? dag then
      lib.hm.dag.entryAfter [ "writeBoundary" ] script
    else
      {
        data = script;
        before = [ ];
        after = [ "writeBoundary" ];
      };
}
