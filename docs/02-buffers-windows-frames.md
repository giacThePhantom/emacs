# 02: Buffers, Windows, and Frames

This is the single most important concept to understand in Emacs. Everything else builds on it.

## The Trinity

```
┌─────────────────────────────────────────────┐
│  Frame  (an OS window)                       │
│  ┌───────────────────┬───────────────────┐   │
│  │  Window 1          │  Window 2         │   │
│  │  ┌─────────────┐   │  ┌─────────────┐  │   │
│  │  │ Buffer A     │   │  │ Buffer B    │  │   │
│  │  │ (my_script   │   │  │ (*Messages*)│  │   │
│  │  │  .py)        │   │  │             │  │   │
│  │  └─────────────┘   │  └─────────────┘  │   │
│  └───────────────────┴───────────────────┘   │
│  Modeline          │          Modeline       │
│  ┌─────────────────────────────────────────┐ │
│  │  Minibuffer                              │ │
│  │  M-x                                      │ │
│  └─────────────────────────────────────────┘ │
└─────────────────────────────────────────────┘
```

### Buffer
A **buffer** is an in-memory Emacs object. It holds text, has a major mode, keymaps, local variables. Buffers display files but can also be:
- `*scratch*` — Elisp scratchpad
- `*Messages*` — log of everything Echo'd
- `*eat*` — terminal session
- `*Magit: project*` — Git status display
- `*lsp-log*` — LSP server output
- `*dap-ui-*` — Debug UI sessions

A buffer can be visible in multiple windows, or in none. `SPC b b` (`consult-buffer`) shows all buffers.

### Window
A **window** is a viewport into a buffer. Multiple windows can display the same buffer (useful for split-view diffs). Windows are arranged in a tree (`C-x 1` closes others, `C-x 2` / `C-x 3` split).

In our config, Evil window navigation uses `SPC w`:
```
SPC w h/j/k/l    →  move cursor between windows
SPC w v          →  vertical split
SPC w s          →  horizontal split
SPC w c          →  close current window
SPC w o          →  close all but current
```

### Frame
A **frame** is an operating system window. Emacs can have multiple frames displaying different windows/buffers. This is how `emacs --daemon` + `emacsclient -c` works — one Emacs process, many frames.

## How It Differs from Vim

| Concept | Neovim | Emacs |
|---------|--------|-------|
| Tab page | `:tabnew` (new tabpage) | `SPC w o` then `C-x b` (or `tab-bar-mode`) |
| Window | `C-w v` (split) | `SPC w v` (via evil, maps to `C-x 3`) |
| Buffer | `:ls`, `:bnext` | `SPC b b` (`consult-buffer`) |
| Hidden buffers | `:bdelete` | `C-x k` (kill) or just ignore |
| Special buffers | `:help`, `:lua` | `*scratch*`, `*Messages*`, `*lsp*` |
| Minibuffer | `:` command-line | `M-x` (or `:` in Evil) |

Key difference: Vim treats buffers and windows as tightly coupled (a window always has a buffer, closing a window removes the buffer). Emacs decouples them: buffers live independently, windows are just views.

## The Minibuffer

The **minibuffer** is the one-line area at the bottom of the frame. It's where:
- `M-x` commands go
- `C-x C-f` file prompts appear
- `:` (Evil ex-commands) work
- `C-s` search prompts appear
- `dap-continue` gets arguments

It's also a complete Emacs buffer (`*Minibuf-0*`), which means it supports:
- Completion (via Vertico, our config)
- History (via savehist)
- All editing commands (including Evil)

## Modes

Every buffer has exactly one **major mode** and zero or more **minor modes**.

### Major Mode
Defines what the buffer is for:
- `python-mode` — Python editing
- `ess-r-mode` — R editing
- `org-mode` — Outline/notes
- `dired-mode` — Directory listing
- `magit-status-mode` — Git status
- `LaTeX-mode` — LaTeX editing

Major modes set syntax highlighting, indentation, keymaps, and more. You can switch with `M-x python-mode` (but you rarely need to — Emacs detects file types).

### Minor Mode
Adds functionality on top:
- `evil-mode` — Vim keybindings everywhere
- `vertico-mode` — Vertical completion in minibuffer
- `flymake-mode` — On-the-fly syntax checking
- `hl-line-mode` — Highlight current line
- `git-gutter-mode` — Show git changes in gutter
- `which-key-mode` — Show available keys

Minor modes can be toggled independently: `M-x which-key-mode` to disable/enable.

### How Our Config Uses Modes

Look at any `init-*.el` file. The pattern is:

```elisp
(use-package python-mode  ;; minor or major mode
  :hook (python-mode . lsp-deferred)  ;; enable LSP when Python mode starts
  :config
  ;; settings
  (setq python-indent-offset 2))
```

The `:hook` keyword says "whenever this mode is activated, run this function." This is the Emacs equivalent of Neovim's `vim.api.nvim_create_autocmd("FileType", ...)`.

## Try It

1. `SPC w v` — split window vertically
2. `SPC b b` — pick a different buffer for the new window
3. `C-h m` — see the major and minor modes active in this buffer
4. `M-x text-mode` — switch to text mode (try it on a Python file — syntax highlighting disappears!)
5. `M-x python-mode` — switch back
6. `M-x hl-line-mode` — toggle current-line highlighting
