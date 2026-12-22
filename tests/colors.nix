{ kromaLib, fixtures }:
{
  testColorHelpersAndLuminanceAccuracy = {
    expr = {
      norm = kromaLib.normalizeHex "#AbC";
      rgb = kromaLib.hexToRgb "#1a1a1e";
      hex = kromaLib.rgbToHex {
        r = 26;
        g = 26;
        b = 30;
      };
      mixed = kromaLib.mix "000000" "ffffff" 0.5;
      alpha = kromaLib.alphaToHex 1.0;
      onBlue = kromaLib.pickOnColor {
        bg = "5197ed";
        dark = "121214";
        light = "ffffff";
      };
      # Exact WCAG contrast on #7e7e7e is 5.17:1 (black) vs 4.06:1 (white): must pick black.
      onMidGray = kromaLib.pickOnColor {
        bg = "7e7e7e";
        dark = "000000";
        light = "ffffff";
      };
      invalidFails = fixtures.fails (kromaLib.normalizeHex "zzzzzz");
    };
    expected = {
      norm = "aabbcc";
      rgb = {
        r = 26;
        g = 26;
        b = 30;
      };
      hex = "1a1a1e";
      mixed = "808080";
      alpha = "ff";
      onBlue = "121214";
      onMidGray = "000000";
      invalidFails = true;
    };
  };
}
