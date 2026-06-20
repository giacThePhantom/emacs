;;; init-git.el --- Magit, git-gutter, Forge -*- lexical-binding: t; -*-

;; Magit — the best Git interface
(use-package magit
  :config
  (setq magit-display-buffer-function
        #'magit-display-buffer-same-window-except-diff-v1))

(define-key evil-normal-state-map (kbd "SPC g s") 'magit-status)
(define-key evil-normal-state-map (kbd "SPC g B") 'magit-blame)

;; Forge — GitHub/GitLab integration
(use-package forge
  :after magit)

;; git-gutter-fringe — change indicators in the fringe
(use-package git-gutter-fringe
  :config
  (global-git-gutter-mode +1))

;; Hunk navigation (SPC g prefix)
(define-key evil-normal-state-map (kbd "SPC g n") 'git-gutter:next-hunk)
(define-key evil-normal-state-map (kbd "SPC g p") 'git-gutter:previous-hunk)
(define-key evil-normal-state-map (kbd "SPC g h") 'git-gutter:popup-hunk)
(define-key evil-normal-state-map (kbd "SPC g r") 'git-gutter:revert-hunk)

(provide 'init-git)
;;; init-git.el ends here
