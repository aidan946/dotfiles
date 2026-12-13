;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

(setq user-full-name "Aidan Stevens"
      user-mail-address "aidanstevens90@gmail.com")

(setq doom-font (font-spec :family "Maple Mono" :size 22 :weight 'regular))

(setq catppuccin-flavor 'mocha)
(setq doom-theme 'catppuccin)

(setq display-line-numbers-type 'relative)

(setq org-directory "~/org/")

(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)

(when-let* ((zsh (executable-find "zsh")))
  (setq shell-file-name zsh))

(when-let* ((fish (executable-find "fish")))
  (setq-default ghostel-shell fish
                explicit-shell-file-name fish))

(add-hook! 'eglot-managed-mode-hook
  (eglot-inlay-hints-mode -1))

(use-package! ocaml-eglot
  :after tuareg
  :hook (tuareg-mode . ocaml-eglot-mode))

(use-package! gleam-ts-mode)
(add-hook 'gleam-ts-mode-hook #'eglot-ensure)

(use-package! agent-shell
  :init
  (setq agent-shell-preferred-agent-config 'pi
        agent-shell-session-strategy 'new
        agent-shell-context-sources nil
        agent-shell-show-welcome-message nil
        agent-shell-header-style 'text
        agent-shell-show-context-usage-indicator t
        agent-shell-show-cost-indicator t
        agent-shell-show-busy-indicator t
        agent-shell-activity-group-expand-by-default nil
        agent-shell-tool-use-expand-by-default nil
        agent-shell-thought-process-expand-by-default nil
        agent-shell-file-display-action '(display-buffer-pop-up-window)))

(defun my/agent-shell-resume ()
  (interactive)
  (require 'agent-shell)
  (let ((agent-shell-session-strategy 'prompt))
    (agent-shell-new-shell)))

(map! :leader
      (:prefix ("a" . "AI")
       :desc "New Pi chat"    "n" #'agent-shell-pi-start-agent
       :desc "Restore chat"   "r" #'my/agent-shell-resume
       :desc "Open shell"     "a" #'agent-shell))
(map! :after agent-shell
      :map agent-shell-mode-map
      :localleader
      :desc "Select model" "m" #'agent-shell-set-session-model
      :desc "Thinking level" "t" #'agent-shell-set-session-thought-level
      :desc "Session options" "s" #'agent-shell-set-session-config-option)

(after! gptel
  (setq gptel-model 'gpt-6.3-astra
        gptel-backend
        (gptel-make-openai-oauth "ChatGPT-Sub"
          :models '(gpt-6.3-astra
                    gpt-6.2-sol
                    gpt-6.1-terra
                    gpt-6-astra
                    gpt-6-sol
                    gpt-6-luna))))


(defun my/dashboard-mug-banner ()
  (propertize
   (string-join
    '("                   "
      "                   "
      "      (  (  (      "
      "       )  )  )     "
      "      (  (  (      "
      "                   "
      "   .-----------.   "
      "   |           |-. "
      "   |           | | "
      "   |           |-' "
      "   |           |   "
      "   '-----------'   ")
    "\n")
   'face '+dashboard-banner))

(setq +dashboard-ascii-banner-fn #'my/dashboard-mug-banner)
