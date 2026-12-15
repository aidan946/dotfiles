;;; notes.el -*- lexical-binding: t; -*-

(defvar my/vault (expand-file-name "~/obsidian/personal/"))

(defun my/capture-hide ()
  (interactive)
  (call-process "umbriel" nil nil nil "msg" "scratchpad-toggle" "notes"))

(defun my/capture-save ()
  (interactive)
  (unless (eq (current-buffer) (get-buffer " *Obsidian capture*"))
    (user-error "Use the capture window"))
  (let* ((text (string-trim (buffer-substring-no-properties (point-min) (point-max))))
         (file (expand-file-name "Inbox.md" my/vault))
         (inbox (find-buffer-visiting file)))
    (when (string-empty-p text) (user-error "Nothing to save"))
    (when (and inbox (buffer-modified-p inbox))
      (user-error "Save your Inbox.md edits before capturing"))
    (write-region (concat "\n" (format-time-string "- **%Y-%m-%d %H:%M** ")
                          (replace-regexp-in-string "\n" "\n  " text) "\n")
                  nil file t 'silent)
    (erase-buffer)
    (set-buffer-modified-p nil)
    (when inbox (with-current-buffer inbox (revert-buffer t t t)))
    (my/capture-hide)))

(defun my/capture-style ()
  ;; A frame created by make-frame skips Doom's server-after-make-frame-hook.
  (doom-init-fonts-h)
  (doom-init-theme-h)
  (setq-local display-line-numbers nil scroll-margin 1
              header-line-format
              '((:propertize "Inbox" face mode-line-buffer-id)
                (:propertize " " display (space :align-to (- right 6)))
                (:eval (format-time-string "%l:%M %p")))
              mode-line-format
              '((:propertize " " display (space :align-to (- right 21)))
                "Esc  Keep draft   Ctrl ↵ Save"))
  (face-remap-set-base 'default '(:height 0.82) 'default)
  (dolist (face '(header-line mode-line mode-line-active mode-line-inactive))
    (face-remap-set-base face '(:height 0.85 :slant normal :box nil)
                         'font-lock-doc-face 'default))
  (hl-line-mode -1)
  (visual-line-mode 1)
  (setq-local evil-emacs-state-cursor '(bar . 2))
  (evil-emacs-state)
  (evil-local-set-key 'emacs (kbd "C-<return>") #'my/capture-save)
  (evil-local-set-key 'emacs (kbd "<escape>") #'my/capture-hide))

(defun my/capture ()
  "Create the frame once. Umbriel handles subsequent toggles."
  (select-frame-set-input-focus
   (make-frame '((window-system . pgtk) (title . "Obsidian Capture")
                 (name . "Obsidian Capture") (width . 60) (height . 10)
                 (internal-border-width . 20) (left-fringe . 0) (right-fringe . 0))))
  (switch-to-buffer (get-buffer-create " *Obsidian capture*"))
  (delete-other-windows)
  (my/capture-style))
