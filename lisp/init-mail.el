;;; init-mail.el --- mu4e email configuration -*- lexical-binding: t; -*-

;; ── mu4e ──────────────────────────────────────────────────────────

(use-package mu4e
  :load-path "/home/giacomo/.local/share/emacs/site-lisp/mu4e"
  :defer 5
  :config
  (setq mu4e-mu-binary "/home/giacomo/.local/bin/mu"
        mu4e-get-mail-command "SASL_PATH=$HOME/.local/lib/sasl2/ /usr/bin/mbsync unitn-channel"
        mu4e-change-filenames-when-moving t
        mu4e-update-interval 300
        mu4e-confirm-quit nil
        mu4e-headers-leave-behavior 'apply
        mu4e-compose-dont-reply-to-self t
        mu4e-view-show-images t
        mu4e-view-show-addresses 't
        mu4e-sent-messages-behavior 'delete
        message-kill-buffer-on-exit t)

  (setq mu4e-maildir (expand-file-name "~/Mail"))

  ;; ── header columns & date format ──────────────────────────────
  (setq mu4e-headers-fields
        '((:human-date . 12)
          (:flags . 4)
          (:from . 24)
          (:subject))
        mu4e-headers-date-format "%d %b %Y"
        mu4e-headers-long-date-format "%d %b %Y %H:%M")

  ;; ── bookmarks ─────────────────────────────────────────────────
  (setq mu4e-bookmarks
        '((:name "Inbox" :query "flag:unread AND maildir:/Inbox" :key ?i)
          (:name "Today" :query "date:today..now" :key ?t)
          (:name "This Week" :query "date:7d..now" :key ?w)
          (:name "Flagged" :query "flag:flagged" :key ?f)
          (:name "With Attachments" :query "mime:application/*" :key ?a)))

  ;; ── aesthetics: Catppuccin Mocha faces ────────────────────────
;; ── aesthetics: Catppuccin Mocha faces ────────────────────────
;; ── aesthetics: Catppuccin Mocha faces ────────────────────────
  (when (display-graphic-p)
    (with-eval-after-load 'mu4e
      (ignore-errors
        (set-face-attribute 'mu4e-header-highlight-face nil
                            :background "#313244" :extend t)
        (set-face-attribute 'mu4e-unread-face nil
                            :foreground "#89b4fa" :weight 'bold)
        (set-face-attribute 'mu4e-flagged-face nil
                            :foreground "#f9e2af")
        (set-face-attribute 'mu4e-replied-face nil
                            :foreground "#a6e3a1")
        (set-face-attribute 'mu4e-trashed-face nil
                            :foreground "#585b70" :strike-through t))))
  ;; send mail via msmtp
  (setq send-mail-function 'sendmail-send-it
        sendmail-program "/usr/bin/msmtp"
        mail-specify-envelope-from t
        mail-envelope-from 'header
        message-sendmail-extra-arguments '("-a" "unitn")
        message-sendmail-f-is-evil t)

  ;; account contexts (extensible for multi-account)
  (setq mu4e-contexts
        `(,(make-mu4e-context
            :name "unitn"
            :enter-func (lambda () (mu4e-message "Enter Unitn context"))
            :leave-func (lambda () (mu4e-message "Leave Unitn context"))
            :match-func (lambda (msg)
                          (when msg
                            (string-match-p
                             "giacomo\\.fantoni@unitn\\.it"
                             (or (mu4e-message-field msg :to) ""))))
            :vars '((user-mail-address . "giacomo.fantoni@unitn.it")
                    (user-full-name . "Giacomo Fantoni")
                    (mu4e-compose-signature . nil)))))

  ;; default to first context
  (mu4e-context-switch :name "unitn")

  ;; org-mu4e integration
  (require 'org-mu4e nil t)
  (setq org-mu4e-link-query-in-headers-mode nil)
  (setq org-mu4e-convert-to-html t)

  ;; include in org-agenda
  (when (boundp 'org-agenda-custom-commands)
    (add-to-list 'org-agenda-custom-commands
                 '("e" "Email tasks" tags-todo "EMAIL" nil) t))

  ;; ── mu4e mode keymaps ─────────────────────────────────────────
  (dolist (m (list mu4e-headers-mode-map mu4e-view-mode-map))
    (define-key m (kbd "a") #'mu4e-action-capture-task-and-move)
    (define-key m (kbd "n") #'mu4e-action-capture-note-and-move)
    (define-key m (kbd "j") #'mu4e-action-capture-journal-and-move)
    (define-key m (kbd "A") #'mu4e-action-move-only)
    (define-key m (kbd "d") #'mu4e-mark-for-trash)
    (define-key m (kbd "!") #'mu4e-mark-for-refile)
    (define-key m (kbd "X") #'mu4e-mark-execute-all))

  ;; ── custom mu4e actions (menu) ────────────────────────────────
  (add-to-list 'mu4e-headers-actions
               '("Capture task" . mu4e-action-capture-task-and-move) t)
  (add-to-list 'mu4e-headers-actions
               '("Capture note" . mu4e-action-capture-note-and-move) t)
  (add-to-list 'mu4e-headers-actions
               '("Capture journal" . mu4e-action-capture-journal-and-move) t)
  (add-to-list 'mu4e-headers-actions
               '("Move only" . mu4e-action-move-only) t)
  (add-to-list 'mu4e-view-actions
               '("Capture task" . mu4e-action-capture-task-and-move) t)
  (add-to-list 'mu4e-view-actions
               '("Capture note" . mu4e-action-capture-note-and-move) t)
  (add-to-list 'mu4e-view-actions
               '("Capture journal" . mu4e-action-capture-journal-and-move) t)
  (add-to-list 'mu4e-view-actions
               '("Move only" . mu4e-action-move-only) t))

;; ── auth-source (pass integration) ─────────────────────────────

(use-package auth-source-pass
  :config
  (auth-source-pass-enable))

;; ── Global shortcuts (SPC e prefix) ────────────────────────────

(define-key evil-normal-state-map (kbd "SPC e m") #'mu4e)
(define-key evil-normal-state-map (kbd "SPC e M") #'mu4e-compose-new)
(define-key evil-normal-state-map (kbd "SPC e u") #'mu4e-update-mail)
(define-key evil-normal-state-map (kbd "SPC e /") #'mu4e-search)

;; ── Capture-finalize hook: apply move mark after capture ──────

(defvar mu4e-capture-move-p nil
  "Non-nil after mu4e capture action, triggers move mark post-capture.")

(defun mu4e-capture-move-maybe ()
  (when mu4e-capture-move-p
    (setq mu4e-capture-move-p nil)
    (condition-case nil
        (mu4e-mark-for-move)
      (error nil))))

(add-hook 'org-capture-after-finalize-hook #'mu4e-capture-move-maybe)

;; ── GTD: email → task/note/journal + move ─────────────────────

(defun mu4e-action-capture-task-and-move (msg)
  "Capture MSG as org task, then mark for move to a maildir."
  (interactive)
  (let ((mu4e-capture-msg msg)
        (mu4e-capture-move-p t))
    (org-capture nil "E")))

(defun mu4e-action-capture-note-and-move (msg)
  "Capture MSG as org note, then mark for move to a maildir."
  (interactive)
  (let ((mu4e-capture-msg msg)
        (mu4e-capture-move-p t))
    (org-capture nil "N")))

(defun mu4e-action-capture-journal-and-move (msg)
  "Capture MSG as journal entry, then mark for move to a maildir."
  (interactive)
  (let ((mu4e-capture-msg msg)
        (mu4e-capture-move-p t))
    (org-capture nil "J")))

(defun mu4e-action-move-only (msg)
  "Mark MSG for move to a maildir without capturing anything."
  (interactive)
  (mu4e-mark-for-move))

;; ── Maildir-flag to org-todo mapping ──────────────────────────

(add-hook 'mu4e-headers-found-hook
          (defun mu4e-gtd-flagged ()
            (when (mu4e-search-query-current)
              (let* ((q (mu4e-search-query-current))
                     (flagged (string-match-p "flag:flagged" q)))
                (message "mu4e: %s" (if flagged "Flag view — GTD active" "Normal view"))))))

(provide 'init-mail)

;; ── Maildir-flag to org-todo mapping ──────────────────────────

(add-hook 'mu4e-headers-found-hook
          (defun mu4e-gtd-flagged ()
            (when (mu4e-search-current-query)
              (let* ((q (mu4e-search-current-query))
                     (flagged (string-match-p "flag:flagged" q)))
                (message "mu4e: %s" (if flagged "Flag view — GTD active" "Normal view"))))))
