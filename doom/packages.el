;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

(package! catppuccin-theme)

(package! ocaml-eglot)

(package! gleam-ts-mode
  :recipe (:host github
           :repo "gleam-lang/gleam-mode"
           :branch "main"
           :files ("gleam-ts-*.el")))

(package! shell-maker)
(package! acp)
(package! agent-shell)
