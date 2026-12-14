;;; chat.el -*- lexical-binding: t; -*-

(defvar my/chat-directory
  (expand-file-name "gptel/" (or (getenv "XDG_DATA_HOME") "~/.local/share/")))
(defvar-local my/chat-folder nil)

(defun my/chat-folder ()
  "Group threads by project, falling back to the current directory."
  (or my/chat-folder
      (let ((root (directory-file-name (expand-file-name (or (doom-project-root) default-directory)))))
        (expand-file-name (format "%s-%s/" (file-name-nondirectory root)
                                  (substring (secure-hash 'sha256 root) 0 10))
                          my/chat-directory))))

(defun my/chat-hide-metadata ()
  "Keep gptel's Markdown file variables below the editable conversation."
  (save-excursion
    (goto-char (point-max))
    (when (search-backward "\n<!-- Local Variables:" nil t)
      (skip-chars-backward "\n")
      (narrow-to-region (point-min) (point)))))

(defun my/chat-save (&optional _beg end)
  (when (buffer-modified-p) (save-buffer))
  (when end
    (goto-char (point-max))
    (skip-chars-backward "\n")))

(defun my/chat-files (folder)
  (when (file-directory-p folder)
    (mapcar #'car (sort (directory-files-and-attributes folder t "\\.md\\'")
                        (lambda (a b)
                          (time-less-p (file-attribute-modification-time (cdr b))
                                       (file-attribute-modification-time (cdr a))))))))

(defun my/chat-new-file (folder)
  (make-directory folder t)
  (expand-file-name (format-time-string "%Y-%m-%d %H%M%S-%6N.md") folder))

(defun my/chat-open (&optional file)
  "Open FILE or return to the most recent thread in this project."
  (require 'gptel)
  (let* ((folder (if file (file-name-directory file) (my/chat-folder)))
         (current (unless file
                    (seq-find (lambda (buf) (equal folder (buffer-local-value 'my/chat-folder buf)))
                              (buffer-list))))
         (buffer (or current
                     (dlet ((+file-templates-inhibit t))
                       (find-file-noselect
                        (or file (car (my/chat-files folder)) (my/chat-new-file folder)))))))
    (select-window (display-buffer-in-side-window
                    buffer '((side . right) (slot . 1) (window-width . 0.35))))
    (unless my/chat-folder
      (setq-local my/chat-folder folder
                  gptel-display-buffer-action '(display-buffer-in-side-window (side . right))
                  gptel-use-tools nil
                  gptel-use-context nil
                  apheleia-inhibit t)
      (when (bound-and-true-p ws-butler-mode) (ws-butler-mode -1))
      (gptel-mode 1)
      (visual-line-mode 1)
      (add-hook 'before-save-hook #'widen -90 t)
      (add-hook 'after-save-hook #'my/chat-hide-metadata 90 t)
      (add-hook 'gptel-post-request-hook #'my/chat-save nil t)
      (add-hook 'gptel-post-response-functions #'my/chat-save nil t)
      (my/chat-hide-metadata)
      (when (zerop (buffer-size))
        (insert (gptel-prompt-prefix-string))
        (set-buffer-modified-p nil)))
    (goto-char (point-max))
    (when (bound-and-true-p evil-local-mode) (evil-insert-state))))

(defun my/chat-toggle ()
  (interactive)
  (let* ((folder (my/chat-folder))
         (window (seq-find (lambda (win)
                             (and (eq (window-parameter win 'window-side) 'right)
                                  (equal folder (buffer-local-value 'my/chat-folder (window-buffer win)))))
                           (window-list))))
    (if window (delete-window window) (my/chat-open))))

(defun my/chat-new ()
  (interactive)
  (my/chat-open (my/chat-new-file (my/chat-folder))))

(defun my/chat-history (&optional all)
  "Resume a project thread. With a prefix argument, include all projects."
  (interactive "P")
  (let* ((files (if all
                    (and (file-directory-p my/chat-directory)
                         (directory-files-recursively my/chat-directory "\\.md\\'"))
                  (my/chat-files (my/chat-folder))))
         (choices
          (mapcar (lambda (file)
                    (with-temp-buffer
                      (insert-file-contents file nil 0 512)
                      (goto-char (point-min))
                      (skip-chars-forward "# \n")
                      (cons (format "%s  %s"
                                    (if all (file-relative-name file my/chat-directory)
                                      (file-name-base file))
                                    (truncate-string-to-width
                                     (buffer-substring (point) (line-end-position)) 72))
                            file))) files)))
    (unless choices (user-error "No saved chats yet"))
    (my/chat-open (cdr (assoc (completing-read "Resume chat: " choices nil t) choices)))))

(defun my/chat-selection (beg end)
  (interactive "r")
  (unless (use-region-p) (user-error "Select text first"))
  (let ((text (buffer-substring-no-properties beg end)))
    (my/chat-open)
    (insert "\n\n```\n" text "\n```\n\n")))

(defun my/chat-model ()
  (interactive)
  (my/chat-open)
  (let ((models (mapcar #'symbol-name (gptel-backend-models gptel-backend))))
    (setq-local gptel-model (intern (completing-read "ChatGPT model: " models nil t)))
    (when (file-exists-p buffer-file-name)
      (set-buffer-modified-p t)
      (save-buffer))
    (force-mode-line-update)))
