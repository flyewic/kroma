{
  lib,
  common,
  mkRenderer,
}:
let
  templatesDir = ../../templates;

  paletteTemplates = {
    mkQtctColors = templatesDir + "/qtct-colors.conf";
    mkUmbrielTheme = templatesDir + "/umbriel.toml";
    mkMicroColorscheme = templatesDir + "/micro.micro";
    mkSteamCss = templatesDir + "/steam.css";
  };

  namedTemplates = {
    mkZellijTheme = templatesDir + "/zellij.kdl";
    mkKdeColorScheme = templatesDir + "/kde.colors";
    mkBatTheme = templatesDir + "/bat.tmTheme";
    mkDiscordCss = templatesDir + "/discord.css";
    mkTelegramTheme = templatesDir + "/telegram.tdesktop-theme";
    mkZenUserChrome = templatesDir + "/zen-userChrome.css";
    mkZenUserContent = templatesDir + "/zen-userContent.css";
  };

  mkGtkCss =
    {
      palette,
      extraCss ? "",
    }:
    let
      rendered = (mkRenderer { inherit palette; }).renderFile (templatesDir + "/gtk.css");
    in
    if extraCss == "" then rendered else "${rendered}\n${extraCss}\n";

  mkBtopTheme =
    args:
    let
      isRawPalette = args ? semantic;
      palette = if isRawPalette then args else args.palette;
      opacity = if isRawPalette then 1.0 else args.opacity or 1.0;
    in
    (mkRenderer {
      inherit palette;
      opacity.terminal = opacity;
    }).renderFile
      (templatesDir + "/btop.theme");
in
lib.mapAttrs (_: common.renderTemplate mkRenderer) paletteTemplates
// lib.mapAttrs (_: common.renderNamedTemplate mkRenderer) namedTemplates
// {
  inherit mkGtkCss mkBtopTheme;
}
