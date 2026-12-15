# Each row is bg, fg, surface, selection, muted, then the six ANSI hues and orange.
let
  theme =
    superfile: row:
    let
      rgb = builtins.map (
        hex:
        assert builtins.match "[0-9a-f]{6}" hex != null;
        "#${hex}"
      ) (builtins.filter builtins.isString (builtins.split " +" row));
      roles = [
        "bg"
        "fg"
        "surface"
        "selection"
        "muted"
        "red"
        "green"
        "yellow"
        "blue"
        "magenta"
        "cyan"
        "orange"
      ];
    in
    assert builtins.length rgb == builtins.length roles;
    {
      inherit superfile;
      colors = builtins.listToAttrs (
        builtins.genList (i: {
          name = builtins.elemAt roles i;
          value = builtins.elemAt rgb i;
        }) (builtins.length roles)
      );
    };
  mocha = theme "catppuccin-mocha"
    "1e1e2e cdd6f4 313244 45475a 7f849c f38ba8 a6e3a1 f9e2af 89b4fa cba6f7 94e2d5 fab387";
in
{
  catppuccin-mocha = mocha // {
    colors = mocha.colors // {
      rosewater = "#f5e0dc";
      lavender = "#b4befe";
      overlay0 = "#6c7086";
      overlay1 = mocha.colors.muted;
      subtext0 = "#a6adc8";
    };
    # Preserve the official Kitty port's normal and bright ANSI colours.
    ansi = [
      "#45475a" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#f5c2e7" "#94e2d5" "#a6adc8"
      "#585b70" "#f37799" "#89d88b" "#ebd391" "#74a8fc" "#f2aede" "#6bd7ca" "#bac2de"
    ];
  };
  rose-pine =
    theme "rose-pine"
      "191724 e0def4 1f1d2e 403d52 908caa eb6f92 9ccfd8 f6c177 31748f c4a7e7 9ccfd8 ebbcba";
  gruvbox-dark =
    theme "gruvbox"
      "282828 ebdbb2 3c3836 504945 928374 fb4934 b8bb26 fabd2f 83a598 d3869b 8ec07c fe8019";
  tokyonight-night =
    theme "tokyonight"
      "1a1b26 c0caf5 24283b 33467c 787c99 f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff ff9e64";
}
