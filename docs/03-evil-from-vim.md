# 03: From Vim to Evil

Evil is not "Vim emulation." It's "Vim's **modal editing model** reimplemented in Emacs Lisp." It's so good that most Emacs users who try it never go back.

## States

Evil has 5 states, mapped to Vim equivalents:

| Evil State | Vim Equivalent | When | Cursor |
|------------|---------------|------|--------|
| `normal` | Normal mode | most of the time | block |
| `insert` | Insert mode | typing text | bar |
| `visual` | Visual mode | selecting text | block |
| `replace` | Replace mode | overwriting | thin bar |
| `emacs` | — | no Vim emulation | box |

The `emacs` state is key: it lets Evil coexist with Emacs-native keybindings. When you're in `emacs` state, Evil does nothing — all Emacs bindings work. This is what `evil-collection` uses: it marks major modes (like `customize-mode`, `dired-mode`, `magit-mode`) to use `emacs` state by default.

## The Leader Key

In Neovim you had `vim.g.mapleader = " "`. Our Emacs config does the same:

```elisp
(evil-set-leader nil (kbd "SPC"))
```

Then we bind `SPC` + something in `evil-normal-state-map`:

```elisp
(define-key evil-normal-state-map (kbd "SPC SPC") 'consult-buffer)
(define-key evil-normal-state-map (kbd "SPC p f") 'projectile-find-file)
```

This is the functional equivalent of:

```lua
vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<CR>")
```

## Keybinding Reference: Neovim → Emacs

### Navigation (Telescope → Consult)

| Neovim | Emacs (Evil) | Action |
|--------|-------------|--------|
| `<leader>sf` / `<leader>ss` | `SPC SPC` | Find file / buffer |
| `<leader>sg` | `SPC s g` | Live grep (ripgrep) |
| `<leader>sw` | `SPC s s` / `SPC s l` | Search word under cursor / line |
| `<leader>sd` | `SPC s d` | Diagnostics |
| `<leader>sh` | `SPC s h` | Help search |
| `<leader>sr` | `SPC s r` | Recent files |
| `<leader>sn` | `SPC .` | Find file (fd) |
| `<leader>/` | `SPC s s` | Search in current buffer |

### LSP (nvim-lspconfig → lsp-mode)

| Neovim | Emacs (Evil) | Action |
|--------|-------------|--------|
| `grr` | `SPC l r` / `grr` | References |
| `gra` | `SPC l a` / `gra` | Code actions |
| `grn` | `SPC l n` / `grn` | Rename |
| `grd` | `SPC l d` / `grd` | Go to definition |
| `gri` | `SPC l i` / `gri` | Go to implementation |
| `grD` | `SPC l t` | Go to type definition |
| `gO` | `SPC i` or `gO` | Document symbols |
| `gW` | `SPC l s` or `gW` | Workspace symbols |
| `K` (hover) | `SPC l h` | LSP UI doc glance |
| `<leader>th` | `SPC t h` | Toggle inlay hints / doc |

### Git (fugitive + gitsigns → Magit + git-gutter)

| Neovim | Emacs (Evil) | Action |
|--------|-------------|--------|
| `:G` / `:Magit` | `SPC g s` | Magit status |
| — | `SPC g b` | Branch |
| — | `SPC g l` | Log |
| — | `SPC g d` | Diff current file |
| — | `SPC g c` | Commit |
| — | `SPC g P` | Push |
| — | `SPC g F` | Pull |
| — | `SPC g B` | Blame |
| `]c` / `[c` (hunks) | `SPC g n` / `SPC g p` | Next/previous hunk |
| `<leader>hs` (stage) | `SPC g s` (hunk) | Stage hunk |
| `<leader>hr` (revert) | `SPC g r` (hunk) | Revert hunk |

### Debugging (nvim-dap → dap-mode)

| Neovim | Emacs (Evil) | Action |
|--------|-------------|--------|
| `<F5>` | `<F5>` / `SPC d c` | Continue |
| `<F1>` | `<F1>` / `SPC d i` | Step into |
| `<F2>` | `<F2>` / `SPC d n` | Step over |
| `<F3>` | `<F3>` / `SPC d o` | Step out |
| `<leader>b` | `SPC d b` | Toggle breakpoint |
| `<leader>B` | `SPC d B` | Conditional breakpoint |
| `<F7>` | `<F7>` / `SPC d u` | Toggle DAP UI |

### Project (projectile)

| Action | Emacs (Evil) |
|--------|-------------|
| Switch project | `SPC p p` |
| Find file in project | `SPC p f` |
| Find directory | `SPC p d` |
| Switch buffer in project | `SPC p b` |
| Recent files in project | `SPC p r` |
| Grep in project | `SPC p g` |
| Run shell command | `SPC p !` |

### Window management

| Action | Emacs (Evil) |
|--------|-------------|
| Move left/down/up/right | `SPC w h/j/k/l` |
| Vertical split | `SPC w v` |
| Horizontal split | `SPC w s` |
| Close window | `SPC w c` |
| Close others | `SPC w o` |
| Move window left | `SPC w H` |
| Move window right | `SPC w L` |

### Other

| Action | Emacs (Evil) |
|--------|-------------|
| Terminal | `SPC '` (toggle eat) |
| Format buffer | `SPC f` |
| Org capture | `SPC o c` |
| Org agenda | `SPC o a` |
| DAP | `SPC d ...` |
| Magit | `SPC g ...` |
| Project | `SPC p ...` |
| Search | `SPC s ...` |
| LSP | `SPC l ...` |
| Window | `SPC w ...` |
| TRAMP HPC | `SPC /` (connect to cluster) |

## What's Different from Neovim

### No Mode-Specific Configs
In Neovim, you use `vim.cmd` or `vim.bo` per filetype. In Emacs, you use `:hook`:

```lisp
;; Neovim equivalent:
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "python",
--   callback = function() vim.bo.shiftwidth = 2 end
-- })

;; Emacs equivalent:
(add-hook 'python-mode-hook
          (lambda () (setq python-indent-offset 2)))
```

### The Escape Key
In Neovim, `<Esc>` exits insert mode and is also used for terminal mode. In Emacs, `<Esc>` is `C-[` (a single Meta prefix emulation). Evil uses `<Esc>` for normal state. **But**: Emacs itself uses `C-g` as "cancel" — this is the universal escape. `C-g` aborts commands, exits the minibuffer, stops LSP. It's closer to `C-c` in Vim.

### The Emacs State
When you encounter Emacs-native keybindings (like `C-x C-s` to save), remember you can also use `:w` in Evil normal mode. But for Emacs-native modes (Magit, Customize, Dired), the buffers use `emacs` state where `C-x C-c` etc. work natively.

### No `:terminal` Equivalent
Neovim has `:term` with job control. Emacs has multiple terminal options:
- `eat` (our config) — pure Elisp, no deps, fast
- `vterm` — needs libvterm, full xterm compat
- `ansi-term` / `eshell` — built-in, slower

Our config uses `eat` via `SPC '` toggle.

## Try It

1. `i` — enter insert state and type some text
2. `<Esc>` — back to normal
3. `SPC SPC` — open buffer finder (Telescope-like)
4. `C-g` — cancel anything
5. `:e ~/.config/emacs/init.el` — Ex command to open this file
6. `C-h f evil-mode` — read about Evil itself (recursive!)
