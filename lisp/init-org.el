;;; init-org.el --- Org mode configuration -*- lexical-binding: t; -*-

;; ── Keybindings (evaluated at load time) ──────────────────────────

(define-key evil-normal-state-map (kbd "SPC o a") #'org-agenda)
(define-key evil-normal-state-map (kbd "SPC o c") #'org-capture)
(define-key evil-normal-state-map (kbd "SPC o t") #'org-todo)
(define-key evil-normal-state-map (kbd "SPC o d") #'org-deadline)
(define-key evil-normal-state-map (kbd "SPC o s") #'org-schedule)
(define-key evil-normal-state-map (kbd "SPC o p") #'org-priority)
(define-key evil-normal-state-map (kbd "SPC o l") #'org-store-link)
(define-key evil-normal-state-map (kbd "SPC o r") #'org-refile)
(define-key evil-normal-state-map (kbd "SPC o x") #'org-export-dispatch)
(define-key evil-normal-state-map (kbd "SPC o i") #'org-clock-in)
(define-key evil-normal-state-map (kbd "SPC o o") #'org-clock-out)
(define-key evil-normal-state-map (kbd "SPC o j") #'org-journal-new-entry)
(define-key evil-normal-state-map (kbd "SPC o f") #'org-roam-node-find)
(define-key evil-normal-state-map (kbd "SPC o n") #'org-roam-node-insert)

;; ── Org Core ──────────────────────────────────────────────────────

(use-package org
  :config
  (setq org-directory "~/org"
        org-default-notes-file "~/org/inbox.org"
        org-archive-location "~/org/archive/done.org::* From %s")

  (setq org-todo-keywords
        '((sequence "TODO(t)" "STARTED(s)" "WAITING(w@)" "|" "DONE(d!)" "CANCELLED(c@)")
          (sequence "IDEA(i)" "|" "ABANDONED(x@)")))

  (setq org-tag-alist
        '((:startgroup . "Context")
           ("phd" . ?p)
           ("startup" . ?s)
           ("personal" . ?l)
           (:endgroup)
          ("meeting" . ?m)
          ("reading" . ?r)
          ("writing" . ?w)
          ("admin" . ?a)
          ("email" . ?e)))

  (setq org-todo-keyword-faces
        '(("TODO"      . (:foreground "#f9e2af" :weight bold))
          ("STARTED"   . (:foreground "#89b4fa" :weight bold))
          ("WAITING"   . (:foreground "#fab387" :weight bold))
          ("DONE"      . (:foreground "#a6e3a1" :weight bold))
          ("CANCELLED" . (:foreground "#6c7086" :weight bold))
          ("IDEA"      . (:foreground "#cba6f7" :weight bold))
          ("ABANDONED" . (:foreground "#585b70" :weight bold))))

  (setq org-agenda-files
        (list "~/org/inbox.org"
              "~/org/phd/index.org"
              "~/org/startup/tasks.org"))

  (setq org-agenda-block-separator ?─
        org-agenda-time-grid
        '((daily today require-timed)
          (800 1000 1200 1400 1600 1800 2000)
          " ┄┄┄┄┄ " "┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄")
        org-agenda-current-time-string "⏰ now ──"
        org-agenda-prefix-format
        '((agenda . " %i %-12:c%?-12t% s")
          (todo   . " %i %-12:c")
          (tags   . " %i %-12:c")
          (search . " %i %-12:c")))

  (setq org-capture-templates
        '(("t" "Task" entry (file+headline "~/org/inbox.org" "Inbox")
           "* TODO %?\n  %i\n")
          ("p" "PhD Task" entry (file+headline "~/org/phd/index.org" "Tasks")
           "* TODO %?\n  SCHEDULED: %^t\n  :PROPERTIES:\n  :CONTEXT: phd\n  :END:\n  %i\n")
          ("s" "Startup Task" entry (file+headline "~/org/startup/tasks.org" "Tasks")
           "* TODO %?\n  SCHEDULED: %^t\n  :PROPERTIES:\n  :CONTEXT: startup\n  :END:\n  %i\n")
          ("m" "Meeting" entry (file+datetree+prompt "~/org/journal/meetings.org")
           "* %?\n  :PROPERTIES:\n  :ATTENDEES: %^g\n  :END:\n  %U\n  %i\n")
          ("r" "Research Log" entry (file+datetree+prompt "~/org/phd/research-log.org")
           "* %?\n  %U\n  %i\n  %a\n")
          ("e" "Event" entry (file+headline "~/org/events/log.org" "Events")
           "* %?\n  :PROPERTIES:\n  :DATE: %^t\n  :END:\n  %i\n")
          ("d" "Documentation" entry (file+headline "~/org/docs/index.org" "Docs")
           "* %?\n  :PROPERTIES:\n  :CREATED: %U\n  :END:\n  %i\n  %a\n")
           ("j" "Journal" entry (file+olp+datetree "~/org/journal/journal.org")
            "* %?\n  %U\n  %i\n")
           ("E" "Email to Task" entry (file+headline "~/org/inbox.org" "Inbox")
            "* TODO %^{Title}\n  :PROPERTIES:\n  :EMAIL: %a\n  :FROM: %:from\n  :DATE: %U\n  :END:\n  %i\n")
           ("N" "Email to Note" entry (file+headline "~/org/inbox.org" "Notes")
            "* %^{Title}\n  :PROPERTIES:\n  :EMAIL: %a\n  :FROM: %:from\n  :DATE: %U\n  :END:\n  %i\n")
           ("J" "Email to Journal" entry (file+datetree "~/org/journal/journal.org")
            "* Processed: %^{Title}\n  :PROPERTIES:\n  :EMAIL: %a\n  :FROM: %:from\n  :END:\n  %i\n  %U\n")))

  (setq org-refile-targets
        '(("~/org/inbox.org" :maxlevel . 2)
          ("~/org/phd/index.org" :maxlevel . 3)
          ("~/org/startup/tasks.org" :maxlevel . 3)
          ("~/org/events/log.org" :maxlevel . 2)
          ("~/org/archive/done.org" :maxlevel . 3)))

  (setq org-log-done 'time
        org-log-into-drawer t
        org-log-reschedule 'time
        org-log-redeadline 'time)

  (setq org-clock-persist t)
  (org-clock-persistence-insinuate)

  (setq org-export-with-broken-links t
        org-export-with-smart-quotes t)

  (with-eval-after-load 'ox
    (require 'ox-latex)
    (require 'ox-md))

  (org-babel-do-load-languages
   'org-babel-load-languages
   '((python . t)
     (shell . t)
     (emacs-lisp . t)))

  (setq org-confirm-babel-evaluate nil)

  (setq org-startup-indented t
        org-hide-emphasis-markers t
        org-ellipsis " ▾"
        org-pretty-entities t
        org-fontify-done-headline t
        org-fontify-quote-and-verse-blocks t
        org-src-fontify-natively t
        org-src-tab-acts-natively t))

;; ── Aesthetics ────────────────────────────────────────────────────

(use-package org-modern
  :straight (org-modern :type git :host github :repo "minad/org-modern")
  :hook (org-mode . org-modern-mode)
  :config
  (setq org-modern-hide-state-header nil
        org-modern-label-border nil
        org-modern-table nil
        org-modern-star 'replace
        org-modern-tag nil))

(use-package org-superstar
  :straight (org-superstar :type git :host github :repo "emacsmirror/org-superstar")
  :hook (org-mode . org-superstar-mode)
  :config
  (setq org-superstar-leading-bullet ?\s
        org-superstar-headline-bullets-list '("◉" "○" "◈" "◇" "•")))

(when (display-graphic-p)
  (set-face-attribute 'org-level-1 nil :height 1.5 :weight 'bold :foreground "#cba6f7")
  (set-face-attribute 'org-level-2 nil :height 1.3 :weight 'bold :foreground "#89b4fa")
  (set-face-attribute 'org-level-3 nil :height 1.15 :weight 'bold :foreground "#a6e3a1")
  (set-face-attribute 'org-level-4 nil :height 1.0 :weight 'bold :foreground "#f9e2af")
  (set-face-attribute 'org-level-5 nil :height 1.0 :weight 'bold :foreground "#fab387")
  (set-face-attribute 'org-level-6 nil :height 1.0 :weight 'bold :foreground "#f38ba8")
  (set-face-attribute 'org-level-7 nil :height 1.0 :weight 'bold :foreground "#cba6f7")
  (set-face-attribute 'org-level-8 nil :height 1.0 :weight 'bold :foreground "#89b4fa")

  (set-face-attribute 'org-tag nil :foreground "#6c7086" :height 0.9)
  (set-face-attribute 'org-date nil :foreground "#94e2d5" :height 0.9)
  (set-face-attribute 'org-block nil :background "#181825" :extend t)
  (set-face-attribute 'org-block-begin-line nil :background "#181825" :foreground "#585b70" :extend t)
  (set-face-attribute 'org-block-end-line nil :background "#181825" :foreground "#585b70" :extend t)
  (set-face-attribute 'org-drawer nil :foreground "#585b70")
  (set-face-attribute 'org-property-value nil :foreground "#6c7086")
  (set-face-attribute 'org-special-keyword nil :foreground "#6c7086")
  (set-face-attribute 'org-table nil :foreground "#94e2d5")
  (set-face-attribute 'org-code nil :foreground "#fab387")
  (set-face-attribute 'org-verbatim nil :foreground "#a6e3a1"))

;; ── Org-roam ──────────────────────────────────────────────────────

(use-package org-roam
  :straight (org-roam :type git :host github :repo "org-roam/org-roam")
  :after org
  :config
  (setq org-roam-directory (expand-file-name "roam" org-directory)
        org-roam-dailies-directory "daily/")
  (org-roam-db-autosync-mode)
  (setq org-roam-capture-templates
        '(("d" "default" plain "%?"
           :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+date: %U\n")
           :unnarrowed t))))

;; ── Org-journal ───────────────────────────────────────────────────

(use-package org-journal
  :straight (org-journal :type git :host github :repo "bastibe/org-journal")
  :after org
  :config
  (setq org-journal-dir (expand-file-name "journal" org-directory)
        org-journal-file-format "%Y-%m-%d.org"
        org-journal-file-header "#+title: %s\n#+date: %s\n\n"))

(provide 'init-org)
