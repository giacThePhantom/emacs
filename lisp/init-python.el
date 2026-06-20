;;; init-python.el --- Python configuration -*- lexical-binding: t; -*-

(defvar my/basedpyright-checked nil)

(use-package pet
  :hook (python-base-mode . pet-mode)
  :config
  (setq pet-providers '(pet-provider-venv)
        pet-virtualenv-dir-names '(".venv" "venv" ".env" "env")))

(defun my/ensure-python-lsp-server ()
  (unless (or my/basedpyright-checked (executable-find "basedpyright-langserver"))
    (setq my/basedpyright-checked t)
    (if (executable-find "pipx")
        (start-process "install-basedpyright" "*python-lsp-install*"
                       "pipx" "install" "basedpyright")
      (message "Install basedpyright: pipx install basedpyright"))))

(add-hook 'python-base-mode-hook #'my/ensure-python-lsp-server)

(setq lsp-pyright-langserver-command "basedpyright"
      lsp-pyright-type-checking-mode "basic"
      lsp-pyright-disable-organize-imports nil)

(use-package lsp-pyright
  :commands lsp-pyright-locate-python)

(add-hook 'python-base-mode-hook
          (lambda ()
            (setq-local lsp-pyright-langserver-command "basedpyright")
            (require 'lsp-pyright)
            (lsp-deferred))
          t)  ;; append — run after pet-mode sets up venv vars

(setq-default python-indent-offset 2
              python-indent-guess-indent-offset nil)

(provide 'init-python)
