{
  bg,
  fg,
  surface,
  selection,
  muted,
  red,
  green,
  yellow,
  blue,
  magenta,
  cyan,
  orange,
}:
''
  ;;; dotfiles-theme.el -*- lexical-binding: t; -*-
  (require 'doom-themes)
  (def-doom-theme dotfiles
    "The active Home Manager theme."
    ((bg '("${bg}" nil nil)) (bg-alt '("${surface}" nil nil))
     (fg '("${fg}" nil nil)) (fg-alt '("${muted}" nil nil))
     (base0 bg) (base1 bg-alt) (base2 '("${selection}" nil "black"))
     (base3 base2) (base4 fg-alt) (base5 fg-alt)
     (base6 fg) (base7 fg) (base8 fg) (grey base4)
     (red '("${red}" nil "red")) (green '("${green}" nil "green"))
     (yellow '("${yellow}" nil "yellow")) (blue '("${blue}" nil "blue"))
     (magenta '("${magenta}" nil "magenta")) (cyan '("${cyan}" nil "cyan"))
     (orange '("${orange}" nil "yellow"))
     (dark-blue blue) (violet magenta) (teal cyan) (dark-cyan cyan)
     (highlight blue) (vertical-bar base2) (selection base2)
     (builtin cyan) (comments grey) (doc-comments grey)
     (constants orange) (functions blue) (keywords magenta)
     (methods blue) (operators cyan) (type yellow) (strings green)
     (variables fg) (numbers orange) (region selection)
     (error red) (warning yellow) (success green)
     (vc-modified orange) (vc-added green) (vc-deleted red)
     (modeline-fg fg) (modeline-fg-alt fg-alt)
     (modeline-bg base2) (modeline-bg-l base2)
     (modeline-bg-inactive bg-alt) (modeline-bg-inactive-l bg-alt))
    ())
''
