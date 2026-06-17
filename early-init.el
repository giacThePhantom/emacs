;;; early-init.el --- Early Configuration -*- lexical-binding: t; -*-

(setq package-enable-at-startup nil)

(setq default-frame-alist
      '((vertical-scroll-bars . nil)
        (horizontal-scroll-bars . nil)
        (tool-bar-lines . 0)
        (menu-bar-lines . 0)))

(setq frame-inhibit-implied-resize t)
