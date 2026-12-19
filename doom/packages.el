;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

;; Themes for `dots theme` (see .chezmoidata/themes.json). Gruvbox and Tokyo
;; Night come with doom-themes.
(package! catppuccin-theme)
(package! autothemer)
(package! rose-pine-emacs
  :recipe (:host github :repo "thongpv87/rose-pine-emacs"))

(package! ocaml-eglot)

(package! gleam-ts-mode
  :recipe (:host github
           :repo "gleam-lang/gleam-mode"
           :branch "main"
           :files ("gleam-ts-*.el")))

(package! agent-shell)

(package! typst-ts-mode
  :recipe (:host codeberg :repo "meow_king/typst-ts-mode"))

(package! typst-preview
  :recipe (:host github :repo "havarddj/typst-preview.el"))
