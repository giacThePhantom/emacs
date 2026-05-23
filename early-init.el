;;; early-init.el --- Early Configuration -*- lexical-binding: t; -*-

;; 1. Prevent the initial graphical flash by setting frame defaults early
(setq default-frame-alist
      '((background-color . "#1e1e2e") ; Catppuccin Mocha Base Dark Blue/Gray
        (foreground-color . "#cdd6f4") ; Catppuccin Mocha Text White
        (vertical-scroll-bars . nil)
        (horizontal-scroll-bars . nil)
        (tool-bar-lines . 0)
        (menu-bar-lines . 0)))

;; 2. Prevent Emacs from resizing the frame code-side during boot (saves time)
(setq frame-inhibit-implied-resize t)
