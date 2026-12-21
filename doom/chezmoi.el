;;; chezmoi.el -*- lexical-binding: t; -*-

(defvar my/chezmoi--action-start nil
  "Where the template action being highlighted starts.")

(defconst my/chezmoi-template-keywords
  (let ((keywords '("block" "break" "continue" "define" "else" "end" "if"
                    "range" "template" "with"))
        (constants '("true" "false" "nil"))
        (limit '(progn
                  (setq my/chezmoi--action-start (point))
                  (save-excursion
                    (if (re-search-forward "-?}}" nil t)
                        (match-beginning 0)
                      (point-max)))))
        (rewind '(goto-char my/chezmoi--action-start)))
    ;; Each action is highlighted piece by piece, so it reads like it does in
    ;; Neovim instead of one flat colour. Anchored matches stop at the closing
    ;; delimiter, and strings and comments come last so they win.
    `(("{{-?"
       (0 font-lock-preprocessor-face t)
       (,(regexp-opt keywords 'symbols)
        ,limit ,rewind (0 font-lock-keyword-face t))
       (,(regexp-opt constants 'symbols)
        ,limit ,rewind (0 font-lock-constant-face t))
       (,(rx ?$ (* (any alnum ?_)))
        ,limit ,rewind (0 font-lock-variable-name-face t))
       (,(rx (group ?. (* (any alnum ?_))))
        ,limit ,rewind (1 'font-lock-property-use-face t))
       (,(rx (group (? ?.) (+ digit) (? ?. (* digit))))
        ,limit ,rewind (1 'font-lock-number-face t))
       (,(rx (or bol (any " \t(|")) (group (any alpha ?_) (* (any alnum ?_))))
        ,limit ,rewind (1 'font-lock-function-call-face keep))
       ("/\\*\\(?:.\\|\n\\)*?\\*/" ,limit ,rewind (0 font-lock-comment-face t))
       (,(rx (or (seq ?\" (* (or (seq ?\\ anything) (not (any ?\" ?\\)))) ?\")
                 (seq ?` (* (not ?`)) ?`)))
        ,limit ,rewind (0 font-lock-string-face t)))
    ("-?}}" (0 font-lock-preprocessor-face t))))
  "Go template actions, highlighted over whatever the host mode does.")

;; Files with no host language to fall back on: the template helpers and
;; chezmoi's own list files.
(define-derived-mode my/chezmoi-template-mode text-mode "Chezmoi"
  "Edit chezmoi source templates that have no other language."
  (setq-local font-lock-defaults '(my/chezmoi-template-keywords t))
  (setq-local font-lock-multiline t))

(add-to-list 'auto-mode-alist
             '("/\\.chezmoi\\(?:external\\.\\(?:toml\\|yaml\\|json\\)\\|ignore\\|remove\\)\\'\\|/\\.chezmoitemplates/"
               . my/chezmoi-template-mode))

;; foo.conf.tmpl is a foo.conf: drop the suffix and look the mode up again, as
;; Emacs does for .gz and .in.
(add-to-list 'auto-mode-alist '("\\.tmpl\\'" nil t))

(defun my/chezmoi-highlight-template ()
  "Add template highlighting to the host mode of a .tmpl buffer."
  (when (and buffer-file-name
             (string-suffix-p ".tmpl" buffer-file-name)
             (not (derived-mode-p 'my/chezmoi-template-mode)))
    (setq-local font-lock-multiline t)
    (font-lock-add-keywords nil my/chezmoi-template-keywords 'append)
    (font-lock-flush)))

(add-hook 'after-change-major-mode-hook #'my/chezmoi-highlight-template)

(defun my/chezmoi-shell-mode ()
  "Use the shell indicated by an extensionless chezmoi source name."
  (let ((shell (pcase (file-name-nondirectory buffer-file-name)
                 ("dot_bash_profile" "bash")
                 ("dot_profile" "sh")
                 ("dot_zshenv" "zsh"))))
    (sh-mode)
    (sh-set-shell shell)))

(add-to-list 'auto-mode-alist
             '("/dot_\\(?:bash_profile\\|profile\\|zshenv\\)\\'" . my/chezmoi-shell-mode))
