# Each row is bg, fg, surface, selection, muted, then the six ANSI hues and orange.
let
  theme =
    plugin: scheme: superfile: mode: row:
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
      inherit
        plugin
        scheme
        superfile
        mode
        ;
      colors = builtins.listToAttrs (
        builtins.genList (i: {
          name = builtins.elemAt roles i;
          value = builtins.elemAt rgb i;
        }) (builtins.length roles)
      );
    };
  cat = variant: theme "catppuccin-nvim" "catppuccin-${variant}" "catppuccin-${variant}";
in
{
  catppuccin-mocha =
    cat "mocha" "dark"
      "1e1e2e cdd6f4 313244 45475a 7f849c f38ba8 a6e3a1 f9e2af 89b4fa cba6f7 94e2d5 fab387";
  catppuccin-macchiato =
    cat "macchiato" "dark"
      "24273a cad3f5 363a4f 494d64 8087a2 ed8796 a6da95 eed49f 8aadf4 c6a0f6 8bd5ca f5a97f";
  catppuccin-frappe =
    cat "frappe" "dark"
      "303446 c6d0f5 414559 51576d 838ba7 e78284 a6d189 e5c890 8caaee ca9ee6 81c8be ef9f76";
  catppuccin-latte =
    cat "latte" "light"
      "eff1f5 4c4f69 e6e9ef ccd0da 6c6f85 d20f39 40a02b df8e1d 1e66f5 8839ef 179299 fe640b";
  rose-pine =
    theme "rose-pine" "rose-pine-main" "rose-pine" "dark"
      "191724 e0def4 1f1d2e 403d52 908caa eb6f92 9ccfd8 f6c177 31748f c4a7e7 9ccfd8 ebbcba";
  gruvbox-dark =
    theme "gruvbox-nvim" "gruvbox" "gruvbox" "dark"
      "282828 ebdbb2 3c3836 504945 928374 fb4934 b8bb26 fabd2f 83a598 d3869b 8ec07c fe8019";
  tokyonight-night =
    theme "tokyonight-nvim" "tokyonight-night" "tokyonight" "dark"
      "1a1b26 c0caf5 24283b 33467c 787c99 f7768e 9ece6a e0af68 7aa2f7 bb9af7 7dcfff ff9e64";
}
