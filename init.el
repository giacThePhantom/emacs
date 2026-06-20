;;; init.el --- Main configuration entry point -*- lexical-binding: t; -*-

(setq gc-cons-threshold (* 50 1024 1024))
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 2 1024 1024))))

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

(require 'init-packages)
(require 'init-ui)
(require 'init-evil)
(require 'init-completion)
(require 'init-lsp)
(require 'init-python)
(require 'init-project)
(require 'init-org)
(require 'init-git)
;; Local paths for mu/mu4e and OAuth2
(setenv "PATH" (concat (getenv "PATH") ":/home/giacomo/.local/bin"))
(setenv "SASL_PATH" (expand-file-name ".local/lib/sasl2" (getenv "HOME")))
(require 'init-mail)

;; Basic UI
(setq inhibit-startup-message t)
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)

;; Basic editing
(setq-default tab-width 2 indent-tabs-mode nil fill-column 88)
(setq native-comp-async-report-warnings-errors nil)
(setq ring-bell-function 'ignore)

;; Built-in niceties
(savehist-mode 1)
(recentf-mode 1)
(global-hl-line-mode 1)

;; Tree-sitter for syntax highlighting
(use-package treesit-auto
  :when (treesit-available-p)
  :config
  (setq treesit-auto-install t)
  (setq treesit-font-lock-level 4) ;; <-- Add this line
  (global-treesit-auto-mode))

(setq mouse-yank-at-point t
      save-interprogram-paste-before-kill t
      auto-save-default nil
      make-backup-files nil)
(fset 'yes-or-no-p 'y-or-n-p)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file nil 'nomessage))
