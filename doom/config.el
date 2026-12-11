;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

 (setq user-full-name "Aidan Stevens"
       user-mail-address "aidanstevens90@gmail.com")

(setq doom-font (font-spec :family "Maple Mono" :size 20 :weight 'regular))
(setq doom-theme 'catppuccin)
(setq display-line-numbers-type 'relative)

(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)

(map! :leader
      :desc "File explorer"          "e" #'dirvish)

(map! :after centaur-tabs
      :n "H" #'centaur-tabs-backward
      :n "L" #'centaur-tabs-forward)

(set-eglot-client! '(elixir-mode elixir-ts-mode heex-ts-mode) '("expert" "--stdio"))
(set-eglot-client! '(nix-mode nix-ts-mode) '("nixd"))
(set-eglot-client! 'gleam-ts-mode '("gleam" "lsp"))
(set-eglot-client! 'roc-ts-mode '("roc" "experimental-lsp"))
(set-eglot-client! 'templ-ts-mode '("templ" "lsp"))

(use-package! gleam-ts-mode
  :mode "\\.gleam\\'")
(use-package! roc-ts-mode
  :mode "\\.roc\\'")
(use-package! templ-ts-mode
  :mode "\\.templ\\'")
(use-package! kdl-mode
  :mode "\\.kdl\\'")


(add-hook! '(gleam-ts-mode-local-vars-hook
             roc-ts-mode-local-vars-hook
             templ-ts-mode-local-vars-hook)
           :append #'lsp!)


(setq org-directory "~/org/")
(use-package! obsidian
  :hook (doom-first-file . global-obsidian-mode)
  :init
  (setopt obsidian-directory "~/obsidian/personal"))

(setq shell-file-name (executable-find "zsh"))
(setq-default vterm-shell "/etc/profiles/per-user/aidan/bin/fish"
              explicit-shell-file-name "/etc/profiles/per-user/aidan/bin/fish")
