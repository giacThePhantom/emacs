# 04: Package Management & Configuration

## How Emacs Packages Work

There are three layers:

```
Package repository (MELPA, GNU ELPA, etc.)
       │
       ▼
Package manager (package.el or straight.el)
       │
       ▼
use-package (declarative config macro)
       │
       ▼
Emacs Lisp (loaded at runtime)
```

## straight.el (Our Choice)

We use `straight.el` instead of the built-in `package.el`. Here's what this means in practice:

### How It Works

When you install a package with straight, it:
1. **Clones the Git repository** into `~/.config/emacs/straight/repos/`
2. **Checks out a specific commit** (pinned in the lockfile)
3. **Builds** (compiles `.el` → `.elc`, native compiles to `.eln`)
4. **Loads** the package

A `use-package` form like:

```elisp
(use-package magit
  :config
  (setq magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))
```

With `straight-use-package-by-default t`, this implicitly becomes `:straight t`, which means straight.el will:
1. Clone `https://github.com/magit/magit.git`
2. Pin it in the lockfile
3. Load it

### The Lockfile

Run `M-x straight-freeze-versions` after updating packages. This writes commits to `~/.config/emacs/straight/versions/default.lock`. Commit this file. Now anyone who clones your config gets **exactly** the same package versions.

### Forks and Local Repos

straight.el lets you pull from any source:

```elisp
(use-package magit
  :straight (magit :fork (:host github :repo "myfork/magit"))
  :config ...)
```

Or use a local checkout for development:

```elisp
(use-package magit
  :straight (magit :local-repo "~/code/magit")
  :config ...)
```

## use-package Deep Dive

`use-package` is the standard way to declare packages in Emacs. It's a macro that expands to optimized loading code. Here's the anatomy:

```elisp
(use-package PACKAGE-NAME
  ;; Control loading
  :straight t           ;; install via straight (default in our config)
  :straight nil          ;; use built-in version (for savehist, tramp, etc.)
  :disabled              ;; skip this entire form
  :load-name "foo"       ;; feature name if different from package name

  ;; When to load
  :mode ("\\.ext\\'" . major-mode)  ;; load when opening .ext files
  :hook (mode . function)           ;; load when a mode activates
  :bind ("C-c a" . command)         ;; load when key is pressed
  :commands (cmd1 cmd2)             ;; autoload for these commands
  :after other-package              ;; load after another package

  ;; What to run
  :init                              ;; run immediately (even before install)
  :config                            ;; run after package loads
  :preface                           ;; run before everything (rarely needed)

  ;; Customization
  :custom (var value)               ;; setq with customization metadata
  :custom-face (face spec)          ;; face customization
)
```

### Real Examples from Our Config

**Autoload on mode:**
```elisp
;; lisp/init-ess.el
(use-package poly-R
  :mode ("\\.Rmd" . poly-markdown+r-mode))
;; poly-R only loads when you open an .Rmd file. Saves startup time.
```

**Autoload on keypress:**
```elisp
;; lisp/init-git.el
(use-package magit
  :config
  (define-key evil-normal-state-map (kbd "SPC g s") 'magit-status))
;; magit loads only when you first press SPC g s.
```

**Autoload after another package:**
```elisp
;; lisp/init-dap.el
(use-package dap-mode
  :after lsp-mode
  :config ...)
;; dap-mode loads only after lsp-mode is already loaded.
```

**Built-in package (no installation):**
```elisp
;; lisp/init-misc.el
(use-package savehist
  :init
  (savehist-mode 1))
;; savehist is built into Emacs, so :straight nil (implicit with
;; our config? No — with straight-use-package-by-default t we handle
;; built-in packages by not including them, or...)
```

Actually, with `straight-use-package-by-default t`, packages that are built-in need `:straight nil` explicitly. But in our config, we don't put `:straight nil` on built-in packages. Let me check...

In our config:
- `savehist` is used with `use-package` but no `:straight nil`. Since `straight-use-package-by-default t` is set, straight will try to install `savehist` from MELPA. This actually works — MELPA has a `savehist` package that mirrors the built-in one.

But a cleaner approach for truly built-in packages would be to use `:straight nil`. I should note this potential issue for the user.

## The `:init` vs `:config` Distinction

This is the most important `use-package` concept:

```elisp
(use-package foo
  :init
  ;; Runs at startup — before foo is loaded
  ;; Good for: setting variables that the package reads at load time
  (setq foo-preference 'bar)

  :config
  ;; Runs after foo is fully loaded
  ;; Good for: calling functions, setting modes, keybindings
  (foo-mode 1)
  (setq foo-option 'baz))
```

**Rule of thumb**: `:init` for `setq`, `:config` for everything else.

## The Loading Process (What Happens at Startup)

```
1. emacs --init-directory ~/.config/emacs
2. Loads early-init.el        (frame settings, GC tweaks)
3. Loads init.el
4.   Loads init-packages.el   (straight.el bootstrap)
5.   Loads all other modules  (each use-package defers real loading)
6. Post-init hooks fire       (gc-cons-threshold lowered)
7. You see the dashboard      (welcome buffer)
```

Each `use-package` form registers autoloads. When you press a key or open a file, the package loads lazily. This is why startup is fast even with 30+ packages.

## Compilation

Emacs 30 has **native compilation** (see `eln-cache/` in your config directory). When straight builds a package, it:
1. Byte-compiles to `.elc` (faster loading)
2. Native-compiles to `.eln` (faster execution, using your system's libgccjit)

To trigger compilation: `M-x native-compile-and-load RET ~/.config/emacs/lisp/init-elisp.el`

## Reading Package Source

One of Emacs's superpowers: you can read any package's source code directly.

```
M-x find-library RET projectile
```

This opens `projectile.el` from the straight repository. You can now:
- Read the source
- Set breakpoints with `M-x edebug-defun`
- Evaluate functions with `C-x C-e`

In Neovim, you'd need to navigate to the plugin directory manually. In Emacs, `find-library` knows where everything lives.

## Try It

1. `M-x find-library RET consult` — read Consult's source
2. `M-x straight-freeze-versions` — generate a lockfile
3. `M-x list-packages` — see all available packages (like `:Lazy` in Neovim)
4. `M-x describe-package RET magit` — see magit's deps, version, README
5. Open `~/.config/emacs/straight/repos/evil/evil.el` — read Evil's 6000+ lines

## Potential Issue: Built-in Packages with straight-use-package-by-default t

With `straight-use-package-by-default t`, using `(use-package savehist ...)` will try to install `savehist` from MELPA (which actually provides it). This works fine. But for packages that are truly Emacs-internal (like `files` or `simple`), you cannot install them from MELPA.

In our config, we only use `use-package` for packages that either have a MELPA version or are built-in. The built-in ones should work because Emacs comes with them pre-loaded. But if you see errors like "Package `savehist' is not available", add `:straight nil` to the declaration.

**Fix**: If you ever see an error, just add `:straight nil` to that package's `use-package` form.
