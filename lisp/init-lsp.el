;;; init-lsp.el --- LSP mode configuration -*- lexical-binding: t; -*-

(define-key evil-normal-state-map (kbd "SPC l r") 'lsp-find-references)
(define-key evil-normal-state-map (kbd "SPC l d") 'lsp-find-definition)
(define-key evil-normal-state-map (kbd "SPC l i") 'lsp-find-implementation)
(define-key evil-normal-state-map (kbd "SPC l t") 'lsp-find-type-definition)
(define-key evil-normal-state-map (kbd "SPC l a") 'lsp-execute-code-action)
(define-key evil-normal-state-map (kbd "SPC l n") 'lsp-rename)
(define-key evil-normal-state-map (kbd "SPC l s") 'lsp-workspace-symbol)
(define-key evil-normal-state-map (kbd "SPC l =") 'lsp-format-buffer)
(define-key evil-normal-state-map (kbd "SPC l x") 'flymake-show-buffer-diagnostics)
(define-key evil-normal-state-map (kbd "SPC l e") 'my/diagnostics-at-point)

(autoload 'flymake-show-buffer-diagnostics "flymake" nil t)

;; Documentation tooltip (K / SPC h d)
(autoload 'eldoc-box-help-at-point "eldoc-box" nil t)
(define-key evil-normal-state-map (kbd "K") #'eldoc-box-help-at-point)
(define-key evil-normal-state-map (kbd "SPC h d") #'eldoc-box-help-at-point)

(use-package lsp-mode
  :commands (lsp lsp-deferred lsp-find-references lsp-find-definition
             lsp-find-implementation lsp-find-type-definition
             lsp-execute-code-action lsp-rename lsp-workspace-symbol
             lsp-format-buffer)
  :config
  (setq lsp-keymap-prefix "C-c l"
        lsp-enable-snippet nil
        lsp-log-io nil
        lsp-restart 'auto-restart
        lsp-enable-folding t
        lsp-enable-text-document-color nil
        lsp-enable-on-type-formatting nil
        lsp-headerline-breadcrumb-enable t
        lsp-modeline-code-actions-enable t
        lsp-modeline-diagnostics-enable t
        lsp-keep-workspace-alive nil
        lsp-completion-provider :capf)

  (lsp-diagnostics-mode 1)
  (require 'lsp-completion)

  ;; Don't try to shutdown dead processes (fixes exit hang)
  (advice-add 'lsp--shutdown-workspace :around
              (lambda (fn &optional restart)
                (let ((proc (lsp--workspace-proc lsp--cur-workspace)))
                  (when (and proc (process-live-p proc))
                    (funcall fn restart)))))

  (setq flymake-fringe-indicator-position 'left-fringe
        flymake-show-diagnostics-at-end-of-line nil
        flymake-wrap-around nil)

  (add-hook 'lsp-mode-hook (lambda ()
    (when (bound-and-true-p evil-mode)
      (evil-define-key 'normal lsp-mode-map
        (kbd "grr") 'lsp-find-references
        (kbd "gra") 'lsp-execute-code-action
        (kbd "grn") 'lsp-rename
        (kbd "grd") 'lsp-find-definition
        (kbd "gri") 'lsp-find-implementation
        (kbd "grt") 'lsp-find-type-definition
        (kbd "gW") 'lsp-workspace-symbol)))))

;; ── Documentation tooltip ──

(use-package eldoc-box
  :straight (eldoc-box :type git :host github :repo "casouri/eldoc-box")
  :config
  (setq eldoc-box-hover-with-eldoc t
        eldoc-box-early-in-headerline nil
        eldoc-box-self-insert-idle 0.3))

;; ── Diagnostics tooltip (SPC l e) ──

(declare-function eldoc-box--display "eldoc-box")

(defun my/diagnostics-at-point ()
  "Show diagnostics on current line in a childframe tooltip."
  (interactive)
  (let* ((diags (flymake-diagnostics (line-beginning-position)
                                     (line-end-position)))
         (text (if diags
                   (mapconcat (lambda (d)
                                (format "[%s] %s"
                                        (flymake-diagnostic-type d)
                                        (flymake-diagnostic-text d)))
                              diags "\n")
                 "No diagnostics on this line.")))
    (eldoc-box--display text)
    (setq eldoc-box--help-at-point-last-point (point))
    (run-with-timer 0.1 nil #'eldoc-box--help-at-point-cleanup)
    (when eldoc-box-clear-with-C-g
      (advice-add #'keyboard-quit :before #'eldoc-box--quit-frame-not-in-childframe))))

(provide 'init-lsp)
