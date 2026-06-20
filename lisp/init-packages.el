;;; init-packages.el --- Package management with straight.el -*- lexical-binding: t; -*-

(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name "straight/repos/straight.el/bootstrap.el" user-emacs-directory))
      (bootstrap-version 6))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(straight-use-package 'use-package)

;; Install built-in packages from straight to get latest versions.
;; Must happen before any other package loads the built-in versions.
(straight-use-package 'transient)  ; magit requires >= 0.4
(straight-use-package 'org)        ; org-roam / org-journal need latest org

(setq straight-use-package-by-default t)
(setq straight-check-for-modifications nil)

(provide 'init-packages)
