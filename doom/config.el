;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;;; Personal settings

(setq user-full-name "Aidan Stevens"
      user-mail-address "aidanstevens90@gmail.com")

(setq org-directory "~/org/")

;;; Appearance

(setq doom-font (font-spec :family "Maple Mono" :size 22 :weight 'regular))

(setq catppuccin-flavor 'mocha)
(setq doom-theme (if (file-readable-p (expand-file-name "noctalia-theme.el" custom-theme-directory))
                     'noctalia
                   'catppuccin))

(setq display-line-numbers-type 'relative)

;;; Editing

(setq scroll-margin 10
      evil-vsplit-window-right t
      evil-split-window-below t)

;;; Keybindings

(map! :n "C-h" #'evil-window-left
      :n "C-j" #'evil-window-down
      :n "C-k" #'evil-window-up
      :n "C-l" #'evil-window-right)

(map! :leader
      :desc "Split window right" "|" #'evil-window-vsplit
      :desc "List TODO comments in buffer" "s T" #'hl-todo-occur
      :desc "Toggle inlay hints" "t h" #'eglot-inlay-hints-mode)

;;; TODO comments

(after! hl-todo
  (setq hl-todo-color-background t
        hl-todo-highlight-punctuation ":"
        hl-todo-wrap-movement t
        hl-todo-keyword-faces
        '(("TODO"       . "#89b4fa")
          ("FIXME"      . "#f38ba8")
          ("FIX"        . "#f38ba8")
          ("BUG"        . "#f38ba8")
          ("HACK"       . "#fab387")
          ("WARN"       . "#f9e2af")
          ("WARNING"    . "#f9e2af")
          ("NOTE"       . "#a6e3a1")
          ("INFO"       . "#a6e3a1")
          ("PERF"       . "#cba6f7")
          ("TEST"       . "#f5c2e7")
          ("REVIEW"     . "#94e2d5")
          ("DEPRECATED" . "#fab387"))))

(custom-set-faces!
  '(hl-todo :foreground "#1e1e2e" :weight bold))

;;; Shells

(when-let* ((zsh (executable-find "zsh")))
  (setq shell-file-name zsh))

(when-let* ((fish (executable-find "fish")))
  (setq-default ghostel-shell fish
                explicit-shell-file-name fish))

;;; Language servers

(after! eglot
  (add-to-list 'eglot-ignored-server-capabilities :documentOnTypeFormattingProvider))

(add-hook! 'eglot-managed-mode-hook
  (eglot-inlay-hints-mode -1))

;;; Debugger

(after! dape
  (setq dape-inlay-hints nil))

;;; Languages

(use-package! ocaml-eglot
  :after tuareg
  :hook (tuareg-mode . ocaml-eglot-mode))

(use-package! gleam-ts-mode)
(add-hook 'gleam-ts-mode-hook #'eglot-ensure)

;;; Agent tasks

(use-package! agent-shell
  :commands (agent-shell-pi-start-agent agent-shell-anthropic-start-claude-code
             agent-shell-openai-start-codex agent-shell-switch-buffer
             agent-shell-send-region-to agent-shell-send-file-to)
  :init
  (setq agent-shell-preferred-agent-config 'pi
        agent-shell-session-strategy 'new
        agent-shell-context-sources '(region)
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
  (dlet ((agent-shell-session-strategy 'prompt)
         (agent-shell-preferred-agent-config nil)
         (agent-shell-agent-configs '(agent-shell-pi-make-agent-config
                                      agent-shell-anthropic-make-claude-code-config
                                      agent-shell-openai-make-codex-config)))
    (agent-shell-new-shell)))

(map! :leader
      (:prefix ("a" . "AI")
       :desc "Open project agent"     "a" #'agent-shell
       :desc "New Pi task"            "n" #'agent-shell-pi-start-agent
       :desc "New Claude Code task"   "c" #'agent-shell-anthropic-start-claude-code
       :desc "New Codex task"         "x" #'agent-shell-openai-start-codex
       :desc "Switch task by status"  "s" #'agent-shell-switch-buffer
       :desc "Resume saved session"   "r" #'my/agent-shell-resume
       :desc "Toggle agent window"    "t" #'agent-shell-toggle
       :desc "Send file to agent"     "f" #'agent-shell-send-file-to
       :desc "Send region to agent"   "v" #'agent-shell-send-region-to
       :desc "Toggle project chat"    "q" #'my/chat-toggle
       :desc "New project chat"       "Q" #'my/chat-new
       :desc "Chat history"           "h" #'my/chat-history
       :desc "Ask about selection"    "e" #'my/chat-selection
       :desc "Change chat model"      "m" #'my/chat-model))

(map! :after agent-shell
      :map agent-shell-mode-map
      :localleader
      :desc "Rename task" "r" #'agent-shell-rename-session
      :desc "Queue follow-up" "q" #'agent-shell-prompt-queue
      :desc "Interrupt task" "i" #'agent-shell-interrupt
      :desc "Select model" "m" #'agent-shell-set-session-model
      :desc "Thinking level" "t" #'agent-shell-set-session-thought-level
      :desc "Session options" "s" #'agent-shell-set-session-config-option)

;;; Quick questions

(after! gptel
  (require 'gptel-openai-oauth)
  (setq gptel-default-mode #'markdown-mode
        gptel-model 'gpt-6-luna
        gptel-backend
        (gptel-make-openai-oauth "ChatGPT-Sub"
          :models '(gpt-6.3-astra
                    gpt-6.2-sol
                    gpt-6.1-terra
                    gpt-6-astra
                    gpt-6-sol
                    gpt-6-luna))))

(load! "chat")
(load! "notes")

(map! :leader
      (:prefix ("n o" . "Obsidian")
       :desc "Inbox" "i" (cmd! (find-file (expand-file-name "Inbox.md" my/vault)))
       :desc "Daily note" "d" (cmd! (browse-url-xdg-open "obsidian://daily?vault=personal"))
       :desc "Search vault" "s" (cmd! (consult-ripgrep my/vault))))

;;; Dashboard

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
