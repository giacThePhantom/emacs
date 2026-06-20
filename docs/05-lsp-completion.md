# 05: LSP, Completion, and Navigation

This document covers the three systems that replace what Neovim does with `nvim-lspconfig`, `telescope.nvim`, and `nvim-cmp`:

| System | Neovim | Emacs |
|--------|--------|-------|
| LSP | nvim-lspconfig | **lsp-mode** |
| Autocompletion | blink.cmp / nvim-cmp | **Corfu** |
| Fuzzy finding | Telescope | **Consult** |
| Minibuffer completion | Telescope / built-in | **Vertico** |
| Completion style | LSP-only | **Orderless** (flexible) |
| Actions | inline | **Embark** (contextual) |
| Completion extras | — | **Cape** (dabbrev, file, keyword) |

## lsp-mode (replaces nvim-lspconfig)

lsp-mode is the most feature-rich LSP client for Emacs. Unlike Eglot (the built-in
alternative), lsp-mode provides:

- Code lens
- Breadcrumbs in header line
- Sideline diagnostics (like inline diagnostics)
- Hover documentation popups
- Built-in server installer (`M-x lsp-install-server`)
- Treemacs integration (symbol tree, errors list)
- DAP integration

### Architecture

```
Major mode (e.g., python-mode)
    │
    ▼
lsp-deferred  (starts LSP when buffer becomes visible)
    │
    ├── lsp-mode.el         (core protocol)
    ├── lsp-ui.el           (UI overlays: sideline, doc, code actions)
    ├── lsp-treemacs.el     (symbol tree in sidebar)
    └── lsp-pyright.el      (Python-specific: configures pyright)
```

### How It's Set Up (init-lsp.el)

```elisp
;; Every language gets LSP via hooks
(use-package lsp-mode
  :hook ((python-mode . lsp-deferred)
         (ess-r-mode . lsp-deferred)
         (LaTeX-mode . lsp-deferred)
         ...)
  :config
  (setq lsp-keymap-prefix "C-c l"
        lsp-enable-snippet nil      ;; snippets interfere with Evil
        lsp-restart 'auto-restart   ;; restart LSP if it crashes
        ...
        lsp-completion-provider :capf))  ;; use Corfu as UI
```

The hooks say: "whenever you open a Python/R/LaTeX file, start the LSP server
in the background." `lsp-deferred` is lazy — it waits for the buffer to be visible.

### LSP Keybindings

| Binding | Command | Description |
|---------|---------|-------------|
| `SPC l r` / `grr` | `lsp-find-references` | Find all references |
| `SPC l d` / `grd` | `lsp-find-definition` | Go to definition |
| `SPC l i` / `gri` | `lsp-find-implementation` | Go to implementation |
| `SPC l t` / `grt` | `lsp-find-type-definition` | Go to type definition |
| `SPC l a` / `gra` | `lsp-execute-code-action` | Apply code action |
| `SPC l n` / `grn` | `lsp-rename` | Rename symbol |
| `SPC l s` / `gW` | `lsp-workspace-symbol` | Search project symbols |
| `SPC l =` | `lsp-format-buffer` | Format buffer |
| `SPC l h` | `lsp-ui-doc-glance` | Show hover doc |
| `SPC t h` | `lsp-ui-doc-toggle` | Toggle doc popup |
| `SPC e` | `lsp-treemacs-errors-list` | Show errors in sidebar |

These mirror your Neovim `gr`-prefixed bindings exactly.

### Language Servers You Need to Install

lsp-mode auto-detects most servers, but you need the binaries on your PATH:

| Language | Server | Installation |
|----------|--------|-------------|
| Python | basedpyright | Auto-installs in venv (via PET pip) or pipx. Manual: `pipx install basedpyright` |
| R | languageserver | Auto-installs on first `.R` file open (to `~/R/` user library) |
| LaTeX | texlab / digestif | `cargo install texlab` or system package |
| Bash | bash-language-server | `npm install -g bash-language-server` |
| Docker | dockerfile-language-server | `npm install -g dockerfile-language-server` |
| JSON | vscode-json-languageserver | Built into emacs, or `npm install -g vscode-json-languageserver` |
| TOML | taplo | `cargo install taplo-cli` |

### Auto-install Behavior

**Python**: When you open a `.py` file, the config checks if `basedpyright-langserver`
is in PATH. If not, it tries (in order):
1. `pip install basedpyright` inside the PET-detected virtual environment
2. `pipx install basedpyright` (Arch's recommended global installation method)
3. Shows a message if neither is available

This works around PEP 668 (Arch's `externally-managed-environment` lock) by
installing inside the venv where `pip` is unconstrained, or via `pipx` which
manages its own venv automatically.

**R**: When you open a `.R` / `.Rmd` / `.Rnw` file, the config checks if the
`languageserver` R package is installed (via `require(languageserver)`). If not,
it runs `install.packages('languageserver')` to your user library (`~/R/`).
No root or sudo needed.

Both installs run asynchronously and emit messages in `*Messages*` when done.
If the install succeeds, reopening the file (or switching to `lsp-restart`)
starts the LSP server seamlessly.

## Completion: The Stack

Emacs LSP completion involves a stack of packages:

```
     User types a character
            │
            ▼
     Corfu (in-buffer popup UI)
            │
            ▼
     completion-at-point-functions (CAPF)
     ├── lsp-mode (from lsp-completion-provider :capf)
     ├── cape-dabbrev (words in open buffers)
     ├── cape-file (file paths)
     └── cape-keyword (programming keywords)
            │
            ▼
     Orderless (flexible matching)
     │  "pyl i" → matches "pylsp", "pylint", "initial"
            │
            ▼
     Vertico (vertical display in minibuffer)
     │  Used by M-x, C-x C-f, consult-buffer, etc.
```

### Corfu (in-buffer popup, like nvim-cmp / blink.cmp)

Corfu provides the popup you see when typing. It auto-triggers after 2 characters
with a 0.1s delay. Keybindings inside the popup:

| Key | Action |
|-----|--------|
| `C-n` / `C-p` | Next / previous candidate |
| `C-e` | Accept (enter) |
| `C-SPC` | Insert separator (for multi-segment completion) |
| `<tab>` | Complete with selected |

```elisp
(use-package corfu
  :config
  (setq corfu-auto t                     ;; auto-trigger
        corfu-auto-delay 0.1             ;; 100ms delay
        corfu-auto-prefix 2              ;; after 2 chars
        corfu-preview-current t          ;; preview in buffer
        corfu-min-width 40               ;; minimum popup width
        corfu-max-width 80)              ;; maximum popup width
  (corfu-popupinfo-mode 1))              ;; show doc string popup
```

### Orderless (completion style, like fzf)

Orderless is the magic that makes fuzzy matching work. It splits your input at
spaces and matches each component independently. This means:

- `pyl i` matches `py` AND `i` → finds `python-lsp-server`, `pylint`, `hypothesis`
- `fnd ref` matches `fnd` AND `ref` → finds `find-references` under `SPC l r`
- `test suit` matches `test` AND `suit` → finds `TestSuite`, `test_suite`

```elisp
(setq completion-styles '(orderless basic)
      completion-category-overrides '((file (styles partial-completion))))
```

Files use `partial-completion` instead (so `/u/s/b` expands to `/usr/share/bash`).

### Vertico (minibuffer vertical display)

Vertico replaces the default horizontal `*Completions*` window with a vertical
list with a current-candidate highlight. It's used by `M-x`, `C-x C-f`,
`consult-buffer`, and basically everything that reads input from the minibuffer.

```elisp
(use-package vertico
  :init
  (vertico-mode 1)
  (setq vertico-cycle t        ;; wrap around at top/bottom
        vertico-count 20))     ;; show 20 candidates
```

## Navigate with Consult (replaces Telescope)

`consult` provides the `:Telescope`-like commands. Instead of `Telescope find_files`,
you use `consult-fd` or `consult-buffer`. Instead of `Telescope live_grep`, you use
`consult-grep` or `consult-ripgrep`.

| Consult command | Telescope equivalent | Binding |
|-----------------|---------------------|---------|
| `consult-buffer` | `<leader>ff` / buffers | `SPC SPC` |
| `consult-fd` | `Telescope fd` | `SPC .` |
| `consult-grep` | `Telescope live_grep` | `SPC s g` |
| `consult-line` | `Telescope current_buffer_fuzzy` | `SPC s s` |
| `consult-recent-file` | `Telescope oldfiles` | `SPC s r` |
| `consult-imenu` | `Telescope symbols` | `SPC i` |
| `consult-flymake` | `Telescope diagnostics` | `SPC s d` |
| `consult-compile-error` | `Telescope quickfix` | `SPC e` |
| `consult-help` | `:help` fuzzy | `SPC s h` |

Consult integrates with `projectile` (via `consult-project-function`) so searches
are scoped to the current project.

## Embark (Actions)

Embark is something Neovim doesn't have a direct equivalent for. It's a contextual
action menu. When you have a selection or a target:

- `C-.` (`embark-act`) shows available actions for the current context
- `C-;` (`embark-dwim`) does "what I mean" (most likely action)

**Examples**:
1. On a file name in a buffer → actions: open, copy, delete, rename
2. On a symbol → actions: `find-definition`, `find-references`, `occur`
3. In a `consult` results buffer → actions: switch to buffer, save, kill
4. On a URL → actions: browse, copy, download
5. In help buffers → actions: find-function, trace-function

Try it: `M-x find-function RET consult-buffer`, then `C-.` on the function name.

## Cape (Completion Sources)

Cape provides additional `completion-at-point` sources that Corfu displays:

- `cape-dabbrev` — complete from words in buffers
- `cape-file` — complete file paths
- `cape-elisp-symbol` — complete Elisp symbols
- `cape-keyword` — complete programming keywords

These give you completion even when LSP isn't available.

## Try It

1. Open a Python file in one of your projects: `SPC p f`, type `bi_scudo`
2. Start typing `from pathlib import P` — Corfu should pop up with `Path`
3. Use `C-n`/`C-p` to navigate, `C-e` to accept
4. Search across project: `SPC s g`, type something like `signatureExtraction`
5. On a match, press `C-.` to see Embark actions (open, grep, etc.)
6. `SPC l d` on any function call → jump to definition
7. `M-x lsp-install-server` — see what servers are available to install
