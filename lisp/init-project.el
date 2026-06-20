;;; init-project.el --- Project management with Projectile -*- lexical-binding: t; -*-

(define-key evil-normal-state-map (kbd "SPC p p") #'projectile-switch-project)
(define-key evil-normal-state-map (kbd "SPC p f") #'projectile-find-file)
(define-key evil-normal-state-map (kbd "SPC p d") #'projectile-find-dir)
(define-key evil-normal-state-map (kbd "SPC p g") #'projectile-grep)
(define-key evil-normal-state-map (kbd "SPC p r") #'projectile-recentf)
(define-key evil-normal-state-map (kbd "SPC p b") #'projectile-switch-to-buffer)
(define-key evil-normal-state-map (kbd "SPC p c") #'projectile-compile-project)
(define-key evil-normal-state-map (kbd "SPC p t") #'projectile-toggle-between-implementation-and-test)
(define-key evil-normal-state-map (kbd "SPC p k") #'projectile-kill-buffers)

(use-package projectile
  :config
  (setq projectile-project-search-path '("~/projects" .2)
        projectile-switch-project-action #'projectile-dired
        projectile-completion-system 'default
        projectile-project-root-files-top-down-recurring
        '(".projectile" ".git" ".venv" "venv" "pyproject.toml" "setup.py" "Cargo.toml"))
  (projectile-mode +1))

(provide 'init-project)
