;;; init-ui.el --- Theme, which-key, dashboard -*- lexical-binding: t; -*-

;; Theme
(setq catppuccin-flavor 'mocha)
(use-package catppuccin-theme
  :defer t
  :init
  (load-theme 'catppuccin t))

;; Which-key: show available keybindings on prefix key pause
(use-package which-key
  :config
  (setq which-key-idle-delay 0.3
        which-key-allow-evil-operators t)
  (which-key-mode 1))

;; Dashboard (startup screen)
(use-package dashboard
  :config
  (setq dashboard-startup-banner 'official
        dashboard-projects-backend 'projectile
        dashboard-items '((recents  . 5)
                          (agenda . 5)
                          (projects . 10))
        dashboard-set-heading-icons t
        dashboard-set-file-icons t
        dashboard-set-footer nil)
  (dashboard-setup-startup-hook))

(add-to-list 'auto-mode-alist '("\\.ya?ml\\'" . yaml-ts-mode))
(add-to-list 'auto-mode-alist '("Dockerfile\\'" . dockerfile-ts-mode))
(add-to-list 'auto-mode-alist '("\\.pbs\\'" . bash-ts-mode))
(add-to-list 'magic-mode-alist '("\\`#!/\\(?:usr/bin/env +\\)?sh" . bash-ts-mode))

(provide 'init-ui)
;;; init-ui.el ends here
