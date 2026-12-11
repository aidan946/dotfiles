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

(after! lsp-mode
  (pcase-dolist (`(,id ,modes ,command)
                 '(("elixir" (elixir-mode elixir-ts-mode heex-ts-mode) ("expert" "--stdio"))
                   ("nix"    (nix-mode nix-ts-mode) ("nixd"))
                   ("gleam"  (gleam-ts-mode) ("gleam" "lsp"))
                   ("roc"    (roc-ts-mode)   ("roc" "experimental-lsp"))
                   ("templ"  (templ-ts-mode) ("templ" "lsp"))))
    (dolist (mode modes)
      (add-to-list 'lsp-language-id-configuration (cons mode id)))
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection command)
      :activation-fn (lsp-activate-on id)
      :server-id (intern (concat "my-" id))
      :priority 10))))  ; win over lsp-mode's built-in clients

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

(use-package! ultra-scroll
  :init
  (setq scroll-conservatively 101
        scroll-margin 0)
  :config
  (ultra-scroll-mode 1))


(setq org-directory "~/org/")
;; Load obsidian only for notes in the vault: loading and indexing it is slow
(use-package! obsidian
  :defer t
  :init
  (setopt obsidian-directory "~/obsidian/personal")
  (add-hook! 'markdown-mode-hook
    (defun +obsidian-enable-in-vault-h ()
      (when (and buffer-file-name
                 (file-in-directory-p buffer-file-name "~/obsidian/personal"))
        (require 'obsidian)
        (obsidian-mode 1)))))

(setq shell-file-name (executable-find "zsh"))
(setq-default vterm-shell "/etc/profiles/per-user/aidan/bin/fish"
              explicit-shell-file-name "/etc/profiles/per-user/aidan/bin/fish")
