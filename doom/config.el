;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;;; Personal settings

(setq user-full-name "Aidan Stevens"
      user-mail-address "aidanstevens90@gmail.com")

(setq org-directory "~/org/")

;;; Appearance

(setq doom-font (font-spec :family "Maple Mono" :size 22 :weight 'regular))

(defvar my/editor-theme-file
  (expand-file-name "editor-theme" (or (getenv "XDG_CONFIG_HOME") "~/.config"))
  "Theme name picked by `my.editorTheme' in nix/common.nix.")

(defvar my/noctalia-syntax-file
  (expand-file-name "noctalia/generated/syntax.json"
                    (or (getenv "XDG_CONFIG_HOME") "~/.config"))
  "Wallpaper palette Noctalia writes in Catppuccin's colour names.")

(defconst my/noctalia-required-colors
  '(accent base blue crust flamingo green lavender mantle maroon mauve
    overlay0 overlay1 overlay2 peach pink red rosewater sapphire sky
    subtext0 subtext1 surface0 surface1 surface2 teal text yellow))

(defun my/noctalia-palette ()
  "Return a complete palette or nil if the file is absent or invalid."
  (condition-case nil
      (with-temp-buffer
        (insert-file-contents my/noctalia-syntax-file)
        (let ((palette (json-parse-buffer :object-type 'alist)))
          (skip-chars-forward " \t\r\n")
          (when (and (eobp)
                     (listp palette)
                     (seq-every-p
                      (lambda (key)
                        (let ((value (alist-get key palette)))
                          (and (stringp value)
                               (string-match-p "\\`#[[:xdigit:]]\\{6\\}\\'" value))))
                      my/noctalia-required-colors))
            palette)))
    ((file-error json-error) nil)))

;; The wallpaper gets its own Catppuccin flavour, so the stock flavours stay
;; untouched and switching back to one needs no restart.
(defvar catppuccin-wallpaper-colors nil
  "Wallpaper palette, used as a Catppuccin flavour.")

(defun my/editor-theme-flavor ()
  "Return the Catppuccin flavour for the chosen theme, defaulting to Mocha."
  (pcase (or (ignore-errors
               (with-temp-buffer
                 (insert-file-contents my/editor-theme-file)
                 (string-trim (buffer-string))))
             "catppuccin-mocha")
    ("wallpaper" (if-let* ((palette (my/noctalia-palette)))
                     (progn (setq catppuccin-wallpaper-colors palette)
                            'wallpaper)
                   'mocha))
    ("catppuccin-macchiato" 'macchiato)
    ("catppuccin-frappe" 'frappe)
    ("catppuccin-latte" 'latte)
    (_ 'mocha)))

(defun my/apply-editor-theme ()
  "Reload Catppuccin if the chosen theme or wallpaper palette changed."
  (interactive)
  (let* ((old-flavor (bound-and-true-p catppuccin-flavor))
         (old-colors catppuccin-wallpaper-colors)
         (flavor (my/editor-theme-flavor)))
    (unless (and (eq flavor old-flavor)
                 (or (not (eq flavor 'wallpaper))
                     (equal old-colors catppuccin-wallpaper-colors)))
      (setq catppuccin-flavor flavor)
      (when (memq 'catppuccin custom-enabled-themes)
        (load-theme 'catppuccin t)))))

(setq catppuccin-flavor (my/editor-theme-flavor)
      doom-theme 'catppuccin)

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

;; Follow the palette: these refresh whenever a theme loads.
(defun my/hl-todo-colors-h ()
  (when (fboundp 'catppuccin-color)
    (let ((faces '(("TODO" . blue) ("FIXME" . red) ("FIX" . red) ("BUG" . red)
                   ("HACK" . peach) ("WARN" . yellow) ("WARNING" . yellow)
                   ("NOTE" . green) ("INFO" . green) ("PERF" . mauve)
                   ("TEST" . pink) ("REVIEW" . teal) ("DEPRECATED" . peach))))
      (setq hl-todo-keyword-faces
            (mapcar (lambda (face) (cons (car face) (catppuccin-color (cdr face))))
                    faces))
      (custom-set-faces `(hl-todo ((t :foreground ,(catppuccin-color 'base) :weight bold))))
      (dolist (buffer (buffer-list))
        (with-current-buffer buffer
          (when (bound-and-true-p hl-todo-mode)
            (hl-todo-mode -1)
            (hl-todo-mode 1)))))))
(add-hook 'doom-load-theme-hook #'my/hl-todo-colors-h)

(after! hl-todo
  (setq hl-todo-color-background t
        hl-todo-highlight-punctuation ":"
        hl-todo-wrap-movement t)
  (my/hl-todo-colors-h))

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
