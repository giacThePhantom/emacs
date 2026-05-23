;; Temporarily raise garbage collection threshold during startup for speed
(setq gc-cons-threshold (* 50 1024 1024))

;; Lower it back to a reasonable level after Emacs has finished loading
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 2 1024 1024))))
(setq inhibit-startup-message t)
(setq inhibit-startup-buffer-menu t)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(setq ring-bell-function 'ignore)
(add-to-list 'default-frame-alist '(maximized . t))
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(use-package catppuccin-theme
  :ensure t
  :config
  (load-theme 'catppuccin t)
  (setq catppuccin-flavor 'mocha) ; Options: latte, frappe, macchiato, mocha
  (catppuccin-reload))

(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode t)

(use-package evil
  :ensure t
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  
  (setq evil-undo-system 'undo-tree)
  
  :config
  (evil-mode 1))

(use-package vertico
  :ensure t
  :init
  (vertico-mode 1)); Turn on vertical completion globally

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1)); Turn on helpful description in the margin
 
(use-package orderless
  :ensure t
  :init
  ;; Configure Emacs's built-in completion styles to use Orderless
  (setq completion-styles '(orderless basic)
	completion-category-defaults nil
	completion-categorry-overrides '((file f9styiles partial-completion))))

(use-package eglot
  ;; Builtin package, no ensure
  :hook
  ((python-mode . eglot-ensure)
   (R-mode . eglot-ensure))
  :config ; Ensures Emacs can find system's language server
  (setq eglot-autoshutdown t)
  ;; This piece of Elisp magic tells Eglot: "Before spawning a python LSP,
  ;; ask PET exactly which python executable and language server binary it should use."
  (with-eval-after-load 'python
    (setq-default eglot-workspace-configuration
                  '((:python (:analysis (:autoSearchPaths t
                                         :useLibraryCodeForTypes t))))))
  
  ;; Inject PET's environment configuration directly into Eglot's startup
  (advice-add 'eglot-lsp-server :before
              (lambda (&rest _)
                (when (derived-mode-p 'python-mode)
                  (pet-eglot-setup)))))

(use-package consult-eglot
  :ensure t
  :after eglot)


(use-package corfu
  :ensure t
  :init ;; Launches before package loads
  (global-corfu-mode)
  :config
  (setq corfu-auto t ; Auto completition popups while typing
	corfu-auto-delay 0.1 ;How long to wait before showing popup
	corfu-auto-prefix 2)) ;Minimum characters before popup

;; Global environment switcher
(use-package envrc
  :ensure t
  :init(envrc-global-mode))

;; Python environment tracker
(use-package pet
  :ensure t
  :config
  (add-hook 'python-mode-hook #'pet-mode)
  (setq pet-providers '(pet-provider-venv
		        pet-provider-poetry
			pet-provider-conda
			pet-provider-pipenv))
  ;; 2. Tell PET to explicitly search for ".env" and "env" folders 
  ;; in addition to the default ".venv"
  (setq pet-virtualenv-dir-names '(".venv" ".env" "env")))

(use-package projectile
  :ensure t
  :init
  (projectile-mode +1)
  :config
  ;; Tell Projectile to scan your home directory for projects
  (setq projectile-project-search-path '("~/projects"))
  
  ;; Bind the Projectile command map to a clean shortcut
  ;; In Evil mode normal state, you can run commands with SPC p (if you bind SPC as leader)
  ;; For now, we will use the standard Emacs 'C-c p' prefix
  (define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map)

  ;; --- AUTOMATION HOOK ---
  ;; Automatically create a .envrc file if it's a new/existing project without one
  (defun my/projectile-auto-envrc-setup ()
    "Ensure a .envrc file exists in the project root and is allowed by direnv."
    (let* ((root (projectile-project-root))
           (envrc (expand-file-name ".envrc" root)))
      (unless (file-exists-p envrc)
        (with-temp-file envrc
          (insert "layout python\n"))
        (message "Auto-generated .envrc for project root: %s" root)
        ;; Authorize direnv inside the project root directory
        (let ((default-directory root))
          (call-process "direnv" nil nil nil "allow")))))

  ;; Run our automation function every time Projectile switches to a project
  (add-hook 'projectile-after-switch-project-hook #'my/projectile-auto-envrc-setup))
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages
   '(catppuccin-theme consult-eglot corfu dashboard envrc evil marginalia
		      orderless pet projectile undo-tree vertico)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(use-package dashboard
  :ensure t
  :config
  ;; 1. Define a function to render the dashboard in new client frames
  (dashboard-setup-startup-hook)
  
  ;; Your existing configuration options
  (setq dashboard-banner-logo-title "Welcome to the Phantom Lab"
        dashboard-startup-banner 'official
        dashboard-center-content t
        dashboard-show-shortcuts nil
        dashboard-items '((recents  . 5)
                          (projects . 5))))

(use-package undo-tree
  :ensure t
  :init
  (global-undo-tree-mode +1)
  :config
  ;; 1. Make undo history persistent across Emacs restarts
  (setq undo-tree-auto-save-history t)
  
  ;; 2. Stop undo-tree from littering your project directories with .~undo-tree~ files.
  ;; This forces Emacs to save all undo history files cleanly in a single centralized cache folder.
  (let ((undo-dir (expand-file-name "undo" user-emacs-directory)))
    (setq undo-tree-history-directory-alist `(("." . ,undo-dir)))
    ;; Create the directory if it doesn't exist yet
    (unless (file-exists-p undo-dir)
      (make-directory undo-dir t)))

  ;; 3. Prevent undo-tree history from crashing on text properties (keeps it stable)
  (setq undo-tree-enable-text-properties nil))

(use-package savehist
  ;; Built-in, no :ensure t needed
  :init
  (savehist-mode 1)
  :config
  ;; 1. Explicitly tell savehist to capture Evil's internal history rings
  (setq savehist-additional-variables
        '(evil-ex-history       ; Stores your history of ":" commands
          evil-search-history)) ; Stores your history of "/" and "?" searches
  
  ;; 2. Set the file path where the history will be saved
  (setq savehist-file (expand-file-name "savehist" user-emacs-directory))
  
  ;; 3. Keep the history file clean by limiting the number of items stored
  (setq history-length 100)
  (setq savehist-save-minibuffer-history t))
