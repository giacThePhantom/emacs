;;; init-completion.el --- Completion and navigation stack -*- lexical-binding: t; -*-

(use-package corfu
  :config
  (setq corfu-auto t
        corfu-auto-delay 0.1
        corfu-auto-prefix 2
        corfu-preview-current t
        corfu-min-width 40
        corfu-max-width 80
        corfu-on-exact-match nil          ; RET inserts newline, doesn't confirm
        corfu-quit-no-match t)            ; quit popup when no matches
  (corfu-popupinfo-mode 1)
  (setq corfu-popupinfo-delay '(0.3 . 0.1))  ; show doc preview after 0.3s, update after 0.1s
  (corfu-mode 1))

(use-package orderless
  :config
  (setq completion-styles '(orderless basic)
        completion-category-overrides '((file (styles partial-completion)))))

(use-package vertico
  :init
  (vertico-mode 1)
  (setq vertico-cycle t
        vertico-count 20))

(use-package consult
  :bind (("C-s" . consult-line)
         ("C-x C-b" . consult-buffer))
  :config
  (setq consult-project-root-function #'projectile-project-root))

(use-package cape
  :config
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-keyword)
  ;; LSP capf non-exclusive — lets Corfu fall through to cape backends
  ;; when LSP returns nothing, instead of cape overriding LSP
  (advice-add 'lsp-completion--capf :around #'cape-wrap-nonexclusive))

(provide 'init-completion)
