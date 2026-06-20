# 01: Emacs Philosophy

> "Emacs is a great operating system, lacking only a decent editor." — classic joke

## What Makes Emacs Different

You come from Neovim — a modal editor engineered for speed. Emacs is something else entirely. Where Neovim is a text editor with a plugin system, Emacs is a **Lisp runtime environment** that happens to edit text.

This isn't marketing speak. It has real consequences:

| Concept | Neovim | Emacs |
|---------|--------|-------|
| Config language | Lua — fast, limited | Emacs Lisp — slower, but **Turing-complete at runtime** |
| Package manager | lazy.nvim + Mason | use-package + straight.el / package.el |
| Session model | One process per terminal | One daemon, many GUI/tty clients |
| Threading model | Single-threaded, async via libuv | Single-threaded, but **everything is a buffer** |
| Extensibility | Plugins with defined APIs | **Everything** at runtime: advice, hooks, advices |

## The Core Insight: M-x

In Emacs, `M-x` is not "run a command" — it's **a REPL for your editor's consciousness**. Every menu item, every keybinding, every UI element calls an Elisp function. There is no hidden layer. You can discover, inspect, and change anything.

```
M-x describe-function     →  see any function's source
M-x find-function         →  jump to its definition
M-x eval-expression       →  run arbitrary Elisp right now
M-x profiler-start        →  profile your editor
M-x trace-function        →  trace calls to any function
```

Compare: in Neovim, `vim.api.nvim_set_keymap` is an API call. In Emacs, `(define-key keymap key def)` is the **same function** the editor itself uses.

## Self-Documentation

Emacs calls itself "the self-documenting editor." This is real:

- `C-h f` (`describe-function`) — docs and source for any function
- `C-h v` (`describe-variable`) — docs and current value for any variable
- `C-h k` (`describe-key`) — what does this key sequence do?
- `C-h m` (`describe-mode`) — what modes are active in this buffer?
- `C-h b` (`describe-bindings`) — all keybindings for this buffer

With `which-key` (see `init-ui.el`), pausing after <kbd>SPC</kbd> shows all available keys — our config's version of Neovim's which-key.nvim.

## The Buffer Model

Everything in Emacs is a buffer. Files are buffers. Directory listings are buffers (`dired`). Shell output is a buffer (`*shell*`). LSP output is a buffer (`*lsp-log*`). Git status is a buffer (Magit). Your terminal is a buffer (`eat`).

```
Buffer                      Contents
─────────────────────────────────────────────────
my_script.py                Your Python code
*scratch*                   Scratchpad (Elisp REPL)
*Messages*                  Echo of everything you've done
*eat*                       Terminal emulator
*Magit: scudo_regression*   Git status
*eldoc for my_script.py*    LSP documentation
```

This is fundamentally different from Vim/Neovim, where only files and a few special buffers exist. In Emacs, **the editor state itself is a set of buffers**.

## Our Config Architecture

The config reflects this philosophy. Instead of a single `init.el` (your old approach), we split it into `lisp/` modules:

```
init.el                     →  entry point, loads everything
lisp/
  init-packages.el          →  straight.el bootstraps package management
  init-evil.el              →  Vim emulation, keybindings
  init-ui.el                →  theme, which-key, dashboard
  init-completion.el        →  Vertico, Corfu, Consult, Embark
  init-lsp.el               →  lsp-mode for all languages
  init-python.el            →  PET, pyright, Python tooling
  init-ess.el               →  R / ESS
  init-org.el               →  Org-mode (lab notebook)
  init-latex.el             →  AUCTeX, RefTeX
  init-git.el               →  Magit, git-gutter
  init-project.el           →  Projectile, TRAMP
  init-dired.el             →  Dired file manager
  init-dap.el               →  Python debugging
  init-term.el              →  eat terminal
  init-misc.el              →  savehist, whitespace, defaults
```

Each module is a `(provide 'init-xxx)` that `init.el` loads with `(require 'init-xxx)`. You can reload individual modules with `M-x load-file RET ~/.config/emacs/lisp/init-xxx.el`.

### Why straight.el?

Your old config used `package.el` (Emacs's built-in). We switched to `straight.el` because:

1. **Reproducibility**: straight clones each package from Git and pins it to a commit in `lisp/straight/lockfile`. This means `M-x straight-freeze-versions` gives you a lockfile you can commit.
2. **Git-native**: You can use `:branch`, `:fork`, `:local-repo` to pull from any fork.
3. **Auditability**: The source lives in `~/.config/emacs/straight/repos/`. You can `M-x find-library` to read any package's source directly.
4. **No more `M-x package-refresh-contents`**: straight auto-updates.

All `use-package` forms use `:straight t` implicitly (set in `init-packages.el`). Built-in packages use `:straight nil`.

## Try It

1. **Open `*scratch*`**: `SPC SPC` and type `*scratch*`, or `C-x b *scratch*`
2. **Run Elisp**: Type `(+ 1 2)` then place cursor after it and `C-x C-e`. The result (`3`) appears in the echo area.
3. **Describe something**: `M-x describe-function RET save-buffer RET`
4. **Find the source**: From the describe-function window, click the file name or press `<RET>` to jump to `files.el` source.
5. **Change it**: In `*scratch*`, type `(setq inhibit-startup-message nil)` and `C-x C-e`. Restart Emacs — it changed! (No config file edit needed.)
