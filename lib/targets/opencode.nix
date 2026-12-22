{ lib, colors }:
{
  mkOpencodeTheme =
    palette:
    let
      b = palette.withHash;
      s = palette.semanticWithHash;
      bgHex = palette.semantic.bg;
      both = color: {
        dark = color;
        light = color;
      };
      diffAddedBg = "#${colors.mix bgHex palette.semantic.success 0.14}";
      diffRemovedBg = "#${colors.mix bgHex palette.semantic.error 0.14}";
    in
    {
      "$schema" = "https://opencode.ai/theme.json";
      defs = {
        primary = s.accent;
        inherit (s) secondary;
        inherit (s) tertiary;
        inherit (s) error;
        inherit (s) warning;
        inherit (s) success;
        inherit (s) orange;
        cyan = b.base0C;
        inherit (s) bg;
        panel = s.surfaceContainerLow;
        element = s.surfaceContainer;
        inherit (s) fg;
        inherit (s) fgMuted;
        inherit (s) fgSubtle;
        inherit (s) border;
        inherit (s) borderSubtle;
        inherit diffAddedBg diffRemovedBg;
      };
      theme = lib.mapAttrs (_: both) {
        primary = "primary";
        secondary = "secondary";
        accent = "primary";
        error = "error";
        warning = "warning";
        success = "success";
        info = "primary";
        text = "fg";
        textMuted = "fgMuted";
        background = "bg";
        backgroundPanel = "panel";
        backgroundElement = "element";
        border = "border";
        borderActive = "primary";
        borderSubtle = "borderSubtle";
        diffAdded = "success";
        diffRemoved = "error";
        diffContext = "fgMuted";
        diffHunkHeader = "fgSubtle";
        diffHighlightAdded = "success";
        diffHighlightRemoved = "error";
        diffAddedBg = "diffAddedBg";
        diffRemovedBg = "diffRemovedBg";
        diffContextBg = "panel";
        diffLineNumber = "fgSubtle";
        diffAddedLineNumberBg = "diffAddedBg";
        diffRemovedLineNumberBg = "diffRemovedBg";
        markdownText = "fg";
        markdownHeading = "primary";
        markdownLink = "primary";
        markdownLinkText = "cyan";
        markdownCode = "success";
        markdownBlockQuote = "fgMuted";
        markdownEmph = "orange";
        markdownStrong = "primary";
        markdownHorizontalRule = "border";
        markdownListItem = "primary";
        markdownListEnumeration = "secondary";
        markdownImage = "primary";
        markdownImageText = "cyan";
        markdownCodeBlock = "fg";
        syntaxComment = "fgSubtle";
        syntaxKeyword = "tertiary";
        syntaxFunction = "primary";
        syntaxVariable = "fg";
        syntaxString = "success";
        syntaxNumber = "orange";
        syntaxType = "warning";
        syntaxOperator = "cyan";
        syntaxPunctuation = "fgMuted";
      };
    };
}
