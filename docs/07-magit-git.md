# 07: Magit — The Git Interface That Makes CLI Feel Primitive

Magit is widely considered the best Git interface on any platform. It's not
"a Git GUI for Emacs" — it's a complete reimagining of how you interact with
version control, built on top of Git.

> "Magit is the killer app that makes Emacs worth learning." — common refrain
> "I installed Emacs just for Magit." — very common refrain

## The Status Buffer

`SPC g s` (`magit-status`) opens the status buffer for the current project:

```
─────────────────────────────────────────────────────────
  Head: main  e3a8b71 "Add covariate correction module"
  Merge: origin/main
─────────────────────────────────────────────────────────
  Untracked files:
  ●   new_analysis.py
─────────────────────────────────────────────────────────
  Unstaged changes:
  ▲   M pipeline.py          (modified)
  ▲   M scripts/lasso.py     (modified)
─────────────────────────────────────────────────────────
  Staged changes:
  ✓   M requirements.txt     (staged)
─────────────────────────────────────────────────────────
  Recent commits:
  e3a8b71 Add covariate correction module (15 minutes ago)
  a9f2c34 Fix permutation test p-value calc (2 hours ago)
  7d8e1cb Initial TCGA BRCA analysis script (3 days ago)
─────────────────────────────────────────────────────────
```

This is a **living buffer**. Every section is actionable. Press:

| Key | Action |
|-----|--------|
| `s` | Stage the thing at point (file or hunk) |
| `S` | Stage all |
| `u` | Unstage |
| `U` | Unstage all |
| `TAB` | Expand/collapse section (file diff) |
| `c c` | Commit (`-v` opens commit message buffer) |
| `b b` | Branch: switch/create |
| `b c` | Branch: checkout new |
| `l l` | Log |
| `l o` | Log for current file |
| `d d` | Diff working tree |
| `d r` | Diff range (e.g., two commits) |
| `P p` | Push |
| `P u` | Push to upstream |
| `F p` | Pull (rebase) |
| `F u` | Pull (merge) |
| `B` | Blame (in a separate buffer) |
| `z z` | Stash |
| `!` | Run git command |
| `$` | Show git process buffer |
| `?` | Help for this section |
| `q` | Quit back to previous buffer |

### The Commit Flow

1. `SPC g s` — open status
2. `s` on files to stage
3. `TAB` on staged files to review the diff
4. `c c` — create commit
5. Write message, `C-c C-c` to finish

The commit message buffer is in `git-commit-mode` with:
- `C-c C-c` — commit
- `C-c C-k` — abort
- First line is the subject (50 chars), second line blank, body wraps at 72

### Interactive Rebase

`l l` to see log, then `r r` on a commit to start rebasing from there.
This is the most common way to clean up history before pushing:

```
pick a9f2c34 Fix permutation test p-value calc
fixup e3a8b71 Add covariate correction module
pick 7d8e1cb Initial TCGA BRCA analysis script
```

`C-c C-c` to apply. Magit walks through the rebase, stopping at conflicts
or completed steps.

### Blame

`B` in status or `SPC g B` in any buffer. Shows:

```
e3a8b71 Giacomo Fantoni (2026-05-30 15:42:23 +0200)  42│def covariate_correct(expr, covariates):
a9f2c34 Giacomo Fantoni (2026-05-30 13:10:00 +0200)  43│    """
                                                      44│    Remove batch effects using OLS.
e3a8b71 Giacomo Fantoni (2026-05-30 15:42:23 +0200)  45│    """
```

Press `RET` on a line to see the full commit. Press `b` to go back in blame
history (to see what came before this commit touched the line).

## Magit vs Neovim's Fugitive

You used `vim-fugitive` in Neovim. Magit is Fugitive's older, more capable
sibling. Key differences:

| Feature | Fugitive | Magit |
|---------|----------|-------|
| Status buffer | Yes | Yes (but one-key operations vs two-key) |
| Visual diff | `:Gdiff` | `TAB` to diffs inline, no split needed |
| Stage hunk | `:Gdiff` then `:Gwrite` | `s` on any hunk |
| Log | `:Gclog` | `l l` |
| Blame | `:Gblame` | `B` |
| Rebase | `:Grebase` | Interactive: `l l` then `r r` |
| Cherry-pick | Manual | `A` |
| Stash | `:Gstash` | `z z` |
| Forge | `:GBrowse` (vim-rhubarb) | `@` in log opens on GitHub |
| Sections | — | All collapsible with `TAB` |

The key insight: Magit treats Git operations as **information to navigate**
rather than commands to run. You stay in one buffer and everything is a key away.

## git-gutter (Changes in the Fringe)

`git-gutter-fringe` shows `+`, `-`, `~` in the left margin (fringe) for
changed lines. The fringe is Emacs's term for the margin between the frame
edge and the text area.

Our config adds hunk navigation:

| Key | Action |
|-----|--------|
| `SPC g n` | Next hunk |
| `SPC g p` | Previous hunk |
| `SPC g h` | Popup hunk diff |
| `SPC g r` | Revert hunk |
| `SPC g s` | Stage hunk |

## Forge (GitHub Integration)

`forge` adds GitHub/GitLab integration to Magit:

| Key | Action |
|-----|--------|
| `@` on a commit | Open on GitHub |
| `#` | List pull requests |
| `C-c C-o` on URL | Open in browser |
| `C-c C-s` | Submit review comment |

## Try It

1. `SPC g s` — open Magit status (on this emacs config repo)
2. `TAB` on "Unstaged changes" to see diffs
3. `l l` — see the log
4. `RET` on the top commit — see full diff
5. `q` to go back
6. `#` — see if there are any branches/PRs (probably not)
7. `SPC g B` in any file — blame it
