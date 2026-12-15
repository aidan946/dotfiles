{
  lib,
  colors,
  mode,
  ansi,
}:
let
  inherit (colors)
    fg
    bg
    surface
    selection
    muted
    red
    green
    yellow
    blue
    magenta
    cyan
    orange
    ;
  names = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "white"
  ];
  terminal = builtins.listToAttrs (
    lib.imap0 (i: name: lib.nameValuePair "terminal.ansi.${name}" (builtins.elemAt ansi i)) (
      names ++ map (name: "bright_${name}") names
    )
  );
in
{
  name = "Dotfiles";
  author = "Aidan Stevens";
  themes = [
    {
      name = "Dotfiles";
      appearance = mode;
      style = terminal // {
        background = bg;
        text = fg;
        "text.muted" = muted;
        "text.accent" = blue;
        border = selection;
        "border.focused" = blue;
        "surface.background" = surface;
        "elevated_surface.background" = surface;
        "panel.background" = surface;
        "status_bar.background" = surface;
        "title_bar.background" = surface;
        "tab_bar.background" = surface;
        "tab.active_background" = bg;
        "tab.inactive_background" = surface;
        "element.hover" = surface;
        "element.selected" = selection;
        "editor.background" = bg;
        "editor.foreground" = fg;
        "editor.gutter.background" = bg;
        "editor.active_line.background" = surface;
        "terminal.background" = bg;
        "terminal.foreground" = fg;
        players = [
          {
            cursor = blue;
            background = blue;
            selection = "${blue}40";
          }
        ];
        error = red;
        warning = yellow;
        created = green;
        modified = orange;
        deleted = red;
        syntax = lib.mapAttrs (_: color: { inherit color; }) {
          attribute = yellow;
          boolean = orange;
          comment = muted;
          "comment.doc" = muted;
          constant = orange;
          constructor = blue;
          function = blue;
          "function.builtin" = cyan;
          keyword = magenta;
          number = orange;
          operator = cyan;
          property = fg;
          punctuation = muted;
          string = green;
          "string.escape" = orange;
          tag = magenta;
          type = yellow;
          variable = fg;
        };
      };
    }
  ];
}
