;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

(package! catppuccin-theme)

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
