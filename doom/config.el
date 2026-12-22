;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-
;;; Personal settings

(setq user-full-name "Aidan Stevens"
      user-mail-address "aidanstevens90@gmail.com")

(setq org-directory "~/org/")

;;; Appearance

(setq doom-font (font-spec :family "CommitMono" :size 22 :weight 'medium)
      display-line-numbers-type 'relative)

;; chezmoi writes the theme from .chezmoidata/themes.json.
(setq doom-theme 'catppuccin)
(load (expand-file-name "dotfiles/theme/doom.el"
                        (or (getenv "XDG_CONFIG_HOME") "~/.config"))
      t t)

(defconst my/pipe-symbol '("|>" . (?\s (Br . Bl) ?\s (Bc . Bc) ?▷)))

(add-hook! 'prog-mode-hook
  (defun my/prettify-pipe-h ()
    (setq-local prettify-symbols-alist (list my/pipe-symbol))
    (prettify-symbols-mode +1)))

;;; Editing

(setq evil-vsplit-window-right t
      evil-split-window-below t)

(after! magit
  (setq magit-diff-refine-hunk 'all))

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

(defun my/hl-todo-colors-h ()
  (setq hl-todo-keyword-faces
        (mapcar (pcase-lambda (`(,keyword . ,face))
                  (cons keyword (face-foreground face nil t)))
                '(("TODO" . font-lock-function-name-face)
                  ("FIXME" . error) ("FIX" . error) ("BUG" . error)
                  ("HACK" . warning) ("WARN" . warning) ("WARNING" . warning)
                  ("NOTE" . success) ("INFO" . success) ("PERF" . font-lock-keyword-face)
                  ("TEST" . font-lock-type-face) ("REVIEW" . font-lock-builtin-face)
                  ("DEPRECATED" . warning))))
  (set-face-attribute 'hl-todo nil :foreground (face-background 'default) :weight 'bold))

;; After Doom's own hl-todo setup, which sets its keyword list and punctuation.
(after! hl-todo
  (setq hl-todo-color-background t
        hl-todo-wrap-movement t)
  (my/hl-todo-colors-h)
  (add-hook 'doom-load-theme-hook #'my/hl-todo-colors-h))

;;; Shells

(when-let* ((zsh (executable-find "zsh")))
  (setq shell-file-name zsh))

(when-let* ((fish (executable-find "fish")))
  (setq-default ghostel-shell fish
                explicit-shell-file-name fish))

;;; Language servers
;; 2. Configure Flymake to avoid aggressive checking & popups (Neovim style)
(after! flymake
  (setq flymake-no-changes-timeout 1.5
        flymake-start-on-newline nil))

;; 3. Pause Flymake while in Evil Insert mode (`update_in_insert = false`)
(add-hook 'evil-insert-state-entry-hook
          (lambda ()
            (when (bound-and-true-p flymake-mode)
              (setq-local flymake-no-changes-timeout nil))))

(add-hook 'evil-insert-state-exit-hook
          (lambda ()
            (when (bound-and-true-p flymake-mode)
              (kill-local-variable 'flymake-no-changes-timeout)
              (flymake-start))))

(after! eglot
  (setq eglot-code-action-indications nil)
  (add-to-list 'eglot-ignored-server-capabilities :documentOnTypeFormattingProvider))

(add-hook! 'eglot-managed-mode-hook
  (eglot-inlay-hints-mode -1))

;;; Diagnostics

(after! flymake
  ;; Show messages for the cursor line only, at the end of the line.
  (setq flymake-inline-diagnostics '((current-line . eol))
        flymake-indicator-type 'margins
        flymake-margin-indicator-position 'left-margin
        flymake-margin-indicators-string
        '((error "󰅚" compilation-error)
          (warning "󰀪" compilation-warning)
          (note "󰋽" compilation-info)))
  ;; Only errors get an underline
  (set-face-attribute 'flymake-warning nil :underline nil)
  (set-face-attribute 'flymake-note nil :underline nil))

;;; Debugger

(after! dape
  (setq dape-inlay-hints nil))

;;; Languages

(use-package! ocaml-eglot
  :after tuareg
  :hook ((tuareg-mode . ocaml-eglot-mode)
         (ocaml-eglot-mode . eglot-ensure))
  :config
  (setq ocaml-eglot-syntax-checker 'flymake))


;; gleam-ts-mode autoloads itself for .gleam files.
(add-hook 'gleam-ts-mode-hook #'eglot-ensure)

(use-package! typst-ts-mode
  :mode "\\.typ\\'"
  :hook (typst-ts-mode . eglot-ensure)
  :config
  ;; Register tinymist with Eglot
  (with-eval-after-load 'eglot
    (add-to-list 'eglot-server-programs
                 '(typst-ts-mode . ("tinymist")))))

(use-package! typst-preview
  :after typst-ts-mode
  :config
  ;; Optional: use "default" for system browser or "xwidget" for inside Emacs
  (setq typst-preview-browser "default"))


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

;; Doom's vertico module binds SPC a to `embark-act' (still on C-;).
(map! :leader "a" nil)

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
(load! "chezmoi")

;;; Notes

(defvar my/vault
  (file-name-as-directory
   (expand-file-name (or (getenv "OBSIDIAN_VAULT") "~/obsidian/personal"))))

(when (eq system-type 'gnu/linux)
  (load! "notes"))

(defun my/open-daily-note ()
  (interactive)
  (let ((vault (file-name-nondirectory (directory-file-name my/vault))))
    (browse-url-default-browser
     (concat "obsidian://daily?vault=" (url-hexify-string vault)))))

(map! :leader
      (:prefix ("n o" . "Obsidian")
       :desc "Inbox" "i" (cmd! (find-file (expand-file-name "Inbox.md" my/vault)))
       :desc "Daily note" "d" #'my/open-daily-note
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
