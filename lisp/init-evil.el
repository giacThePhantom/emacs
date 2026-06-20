;;; init-evil.el --- Vim emulation with Evil -*- lexical-binding: t; -*-

(setq evil-want-integration t)
(setq evil-want-keybinding nil)
(setq evil-undo-system 'undo-tree)
(setq evil-want-C-i-jump nil)
(setq evil-vsplit-window-right t)
(setq evil-split-window-below t)

(use-package evil
  :config
  (evil-mode 1)

  (define-key evil-normal-state-map (kbd "SPC SPC") 'consult-buffer)

  (define-key evil-normal-state-map (kbd "[ d") 'flymake-goto-prev-error)
  (define-key evil-normal-state-map (kbd "] d") 'flymake-goto-next-error)

  (define-key evil-normal-state-map (kbd "SPC w v")
    (lambda () (interactive) (evil-window-vsplit) (other-window 1)))
  (define-key evil-normal-state-map (kbd "SPC w s")
    (lambda () (interactive) (evil-window-split) (other-window 1)))
  (define-key evil-normal-state-map (kbd "SPC w c") 'delete-window)
  (define-key evil-normal-state-map (kbd "SPC w o") 'delete-other-windows)
  (define-key evil-normal-state-map (kbd "SPC w h") 'evil-window-left)
  (define-key evil-normal-state-map (kbd "SPC w j") 'evil-window-down)
  (define-key evil-normal-state-map (kbd "SPC w k") 'evil-window-up)
  (define-key evil-normal-state-map (kbd "SPC w l") 'evil-window-right)
  (define-key evil-normal-state-map (kbd "SPC w H") 'evil-window-move-far-left)
  (define-key evil-normal-state-map (kbd "SPC w J") 'evil-window-move-far-right)
  (define-key evil-normal-state-map (kbd "SPC w K") 'evil-window-move-very-top)
  (define-key evil-normal-state-map (kbd "SPC w L") 'evil-window-move-very-bottom))

(use-package undo-tree
  :init
  (global-undo-tree-mode +1)
  :config
  (setq undo-tree-auto-save-history t)
  (let ((undo-dir (expand-file-name "undo" user-emacs-directory)))
    (setq undo-tree-history-directory-alist `(("." . ,undo-dir)))
    (unless (file-exists-p undo-dir)
      (make-directory undo-dir t)))
  (setq undo-tree-enable-text-properties nil))

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

(use-package evil-commentary
  :config
  (evil-commentary-mode))

(provide 'init-evil)
