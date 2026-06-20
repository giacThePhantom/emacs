# 08: Your Bioinformatics Research Workflow in Emacs

This document ties everything together into a coherent research workflow,
showing how Emacs supports each phase of your work.

## Phase 1: Project Setup

You have 8+ projects in `~/projects/` ranging from algorithm development
(`bi_scudo_regression`) to large-scale TCGA analysis to a Django/Streamlit
startup (EnjoyTheLab).

### Switching Between Projects

```
SPC p p  →  Projectile switch project
```

You see a list of your projects. Select one. Projectile automatically:
1. Changes to the project root
2. Loads `.envrc` (via envrc mode)
3. Detects the Python virtual environment (via PET)
4. Sets up LSP pointing to the right Python interpreter
5. Runs the `my/projectile-auto-envrc-setup` hook (creates `.envrc` if missing)

No manual `source venv/bin/activate` needed. No `:Lsp restart`.

### Opening Files

```
SPC .    →  consult-fd (fast file finder using fd)
SPC p f  →  Projectile find file (uses your project root)
SPC SPC  →  consult-buffer (files + buffers + bookmarks)
```

All three use Vertico for the UI and Orderless for fuzzy matching.
`SPC .` is faster for large projects (fd is instant).

## Phase 2: Data Exploration

You work with CSV, Excel, JSON, TSV data files.

### Dired (File Manager)

```
SPC p d  →  Projectile find directory
```

Dired opens. Navigation:
- `h` / `l` — go up / enter directory
- `m` — mark files
- `C` — copy marked
- `R` — rename (or `r` for wdired — edit names as text!)
- `z` — compress
- `!` — run shell command on marked files
- `I` — invert marks
- `TAB` — toggle subtree (if dired-subtree loaded)
- `C-c C-p` — image-dired (thumbnail preview)

Dired is the equivalent of `ranger` on steroids.

### Viewing CSVs

`csv-mode` (comes with Emacs) aligns columns:

```
M-x csv-mode  →  toggle CSV column alignment
```

For larger datasets, use `M-x ess-view-data` or `M-x ess-display-data`
to view within R/ESS.

## Phase 3: Writing Code

### Python

Files open with:
- `python-mode` (major mode)
- `lsp-mode` with `lsp-pyright` (LSP)
- `pet-mode` (venv tracking)
- `corfu` (autocompletion)
- `flymake-lsp` (diagnostics from pyright)
- `hl-line-mode` (current line highlight)

Your key workflows:

| Action | Key | Description |
|--------|-----|-------------|
| Rename | `SPC l n` / `grn` | Rename symbol across project |
| Code action | `SPC l a` / `gra` | Auto-import, quick fix |
| Format | `SPC f` | Format with black (via format-all) |
| Test | `SPC r` | Run pytest (python-pytest-dispatch) |
| REPL | `M-x run-python` | Open Python interpreter |
| Debug | `SPC d c` / `F5` | Start debugger |
| Doc | `SPC l h` | Hover documentation |

### R / ESS

`ess-r-mode` with polymode for `.Rmd`/`.Rnw` files:

| Action | Key | Description |
|--------|-----|-------------|
| Evaluate line | `SPC R s` | Send line to R REPL |
| Evaluate buffer | `SPC R b` | Send entire file |
| Evaluate region | `SPC R r` | Send selected region |
| R REPL | `M-x R` | Start R inferior process |

The R REPL runs in a `*R*` buffer. You can switch to it (`SPC b b *R*`)
and interact directly. Graphics open in X11/Quartz.

### LaTeX

`LaTeX-mode` (AUCTeX) with `reftex` for citations:

| Action | Key | Description |
|--------|-----|-------------|
| Compile | `C-c C-c` | Run latexmk |
| View | `C-c C-v` | Open PDF (Zathura) |
| Insert citation | `C-c [` | RefTeX citation selector |
| Insert ref | `C-c )` | RefTeX reference selector |
| Section | `C-c C-s` | Insert section command |
| Environment | `C-c C-e` | Insert environment (figure, table) |

PDF viewing with `pdf-tools` (if installed) gives you:
- `C-s` search in PDF
- `C-c C-o` open PDF at point
- Annotations, links back to source

## Phase 4: Lab Notebook (Org-mode)

Keep a running lab notebook in Org-mode.

```
SPC o c n  →  capture timestamped note with link to current context
```

Example note:

```org
* TODO Investigate batch effect in predictomics RNA-seq
  [2026-05-30 Sat 15:42]
  [[file:~/projects/predictomics/scripts/combat_normalization.R::25]]
  
  The ComBat normalization is producing negative values for
  low-expressed genes. Need to try:
  1. log2 transformation before ComBat
  2. limma::removeBatchEffect instead
  
  #+BEGIN_SRC R :session predictomics :results output
  library(limma)
  data <- readRDS("data/normalized_counts.rds")
  corrected <- removeBatchEffect(data, batch = data$batch)
  summary(corrected)
  #+END_SRC
  
  Results: see [[file:~/projects/predictomics/notes.org::*Batch correction]]
```

`C-c C-c` on the R block executes it and appends output below.

### Weekly Review

```
SPC o a n  →  Org Agenda: "n" for the custom agenda+TODO view
```

Review:
- What did I do this week? (closed TODOs)
- What's blocked? (WAITING items)
- What's next? (TODO items)

### Logging Data File Locations

Use `org-attach` to track which datasets your analysis uses:

```
C-c C-a a  →  attach file (copies to data/<id>/)
C-c C-a l  →  attach link (doesn't copy, just references)
```

## Phase 5: HPC Cluster Access (TRAMP)

This is critical for bioinformatics. You probably run jobs on a PBS cluster.

### Connect

```
SPC /  →  prompt for hostname
```

This runs `(dired /ssh:hostname:~/projects/)` — your project directory on the
cluster appears as a local filesystem.

### Edit Remote Files

```
C-x C-f /ssh:cluster:/home/giacomo/projects/predictomics/scripts/lasso.py
```

Opens the file via SSH. TRAMP handles:
- Transparent file transfer (chunks over SSH)
- LSP on remote files (if the language server is available)
- Dired operations (copy, rename, delete)
- Magit (yes, Magit works over TRAMP!)

### Run Commands on Cluster

In an eat terminal:
```
SPC '  →  shell on local machine
ssh cluster  →  SSH into cluster
```

Or via TRAMP:
```
C-x C-f /ssh:cluster:/path/to/pbs_script.pbs
M-x compile RET ssh cluster 'qsub script.pbs' RET
```

### Org-babel Remote Execution

In your Org notebook:

```org
#+BEGIN_SRC sh :dir /ssh:cluster:/home/giacomo/projects/predictomics :results output
module load python/3.10
cd scripts
python combat_normalization.py --input ../data/expression.csv --output ../data/corrected.csv
#+END_SRC
```

`C-c C-c` runs it on the cluster and captures output.

## Phase 6: Version Control with Magit

Your standard workflow with a project:

```
SPC g s     →  open Magit status
s           →  stage files
TAB         →  review diffs
c c         →  commit with message
C-c C-c     →  finish commit

P p         →  push
b b         →  create branch for new experiment
l l         →  review history
B           →  blame to find who wrote a function
```

For papers (LaTeX in `predictomics/`), use the same flow. Magit handles
binary files (PDFs) gracefully.

## Phase 7: Conferences and Writing

### Abstract Submission

Your `giacThePhantom.github.io` project has the conference abstracts
(`abstracts/bits2026.html`, `abstracts/cibb2025.html`). Use:

```
M-x html-mode  →  edit HTML directly
C-c C-c        →  preview in browser (if `browse-url` configured)
```

Or write in Org-mode and export to HTML:

```org
#+TITLE: Inference of continuous clinical variables from omics datasets
#+AUTHOR: Giacomo Fantoni
#+OPTIONS: toc:nil num:nil

* Introduction
  Rank-based methods for biomarker discovery...

* Methods
  BI-SCUDO Regression algorithm...

* Results
  #+ATTR_HTML: :width 600
  [[file:results/scudo_vs_lasso.png]]
```

`C-c C-e h H` → export to HTML.

### Paper Writing in LaTeX

```
SPC p p → switch to predictomics project
SPC p f → find paper.tex
```

AUCTeX provides:
- `C-c C-c` → latexmk (compiles with bibtex)
- `C-c [` → insert citation (RefTeX shows reference browser)
- `C-c C-s` → insert section
- `C-c C-e` → insert environment
- `C-c .` → mark/insert cross-reference

RefTeX browser shows your `.bib` entries with previews. Type `scudo` to
filter. Press `<RET>` to insert `\citep{fantoni2026scudo}`.

### Creating Figures

Use Org-babel with R or Python:

```org
* Figure 3: Model comparison
  #+BEGIN_SRC R :file figures/model_comparison.pdf :width 800 :height 600
  library(ggplot2)
  library(ggpubr)
  df <- read.csv("data/results.csv")
  p <- ggboxplot(df, x = "method", y = "rpd", color = "method") +
       stat_compare_means()
  ggsave("figures/model_comparison.pdf", p, width = 8, height = 6)
  #+END_SRC
```

`C-c C-c` generates the PDF and embeds it in the Org buffer.

## Phase 8: Daily Drivers Summary

Here's your complete cheat sheet:

### Essential (memorize these)
| Key                   | Action                |
|-----------------------|-----------------------|
| `SPC SPC`             | Find file/buffer      |
| `SPC p p`             | Switch project        |
| `SPC s g`             | Search across project |
| `SPC g s`             | Git status            |
| `SPC '`               | Terminal              |
| `C-g`                 | Cancel anything       |
| `C-x C-s`             | Save                  |
| `C-x C-c`             | Quit Emacs            |
| `SPC b b`             | List buffers          |
| `SPC w h/j/k/l`       | Move between windows  |
| `SPC w v` / `SPC w s` | Split window          |

### Language-specific
| Key               | Action                     |
|-------------------|----------------------------|
| `K` / `SPC h d`   | Show documentation tooltip |
| `SPC l r` / `grr` | Find references            |
| `SPC l d` / `grd` | Go to definition           |
| `SPC l n` / `grn` | Rename                     |
| `SPC l a` / `gra` | Code actions               |
| `SPC l =`         | Format                     |
| `SPC d c` / `F5`  | Debug continue             |
| `SPC R s`         | Send line to R             |
| `SPC r`           | Run pytest                 |

### Org-mode
| Key       | Action              |
|-----------|---------------------|
| `SPC o c` | Capture note/task   |
| `SPC o a` | Agenda              |
| `C-c C-c` | Execute babel block |
| `C-c C-t` | Cycle TODO state    |
| `C-c C-e` | Export              |
| `TAB`     | Fold/unfold heading |

### Project management
| Key       | Action                       |
|-----------|------------------------------|
| `SPC p p` | Switch project               |
| `SPC p f` | Find file in current project |
| `SPC p d` | Browse project directory     |
| `SPC p g` | Grep in project              |
| `SPC p r` | Recent files in project      |
| `SPC p b` | Switch to project buffer     |
| `SPC p c` | Compile project              |
| `SPC p t` | Toggle between impl and test |
| `SPC p k` | Kill all project buffers     |

Projectile auto-detects projects by `.git`, `.venv`, `pyproject.toml`, `setup.py`,
and `Cargo.toml`. It scans `~/projects/`. When you switch projects, `pyvenv-auto`
activates the virtualenv (if `.venv/` exists at the project root) and displays
the venv name in the modeline.

### Navigation
| Key           | Action                   |
|---------------|--------------------------|
| `SPC s g`     | Grep project             |
| `SPC s s`     | Search line in buffer    |
| `SPC .`       | Find file (fd)           |
| `SPC i`       | Imenu (symbols in file)  |
| `SPC /`       | Connect to HPC cluster   |
| `] d` / `[ d` | Next/previous diagnostic |

## First Day Plan

1. **Open Emacs**: `emacs` (you'll see the dashboard)
2. **Open a file**: `SPC p f`, navigate to `bi_scudo_regression`
3. **Test LSP**: Open a `.m` file or a `.py` file — check that `lsp-mode` activates (look for breadcrumbs in header line)
4. **Test completion**: Start typing in a Python file, Corfu should trigger
5. **Test Magit**: `SPC g s` on this Emacs config repo
6. **Test Org**: `SPC o c n` — create a note
7. **Test Eat**: `SPC '` — get a shell

If something doesn't work:
- `M-x straight-pull-all` → update all packages
- `M-x straight-rebuild-all` → rebuild broken packages
- Check `*Messages*` buffer for errors (`C-x b *Messages*`)
