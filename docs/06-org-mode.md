# 06: Org-mode for Research

Org-mode is the single biggest reason people use Emacs. It's an outliner, a
task manager, a notebook, a publishing system, and a literate programming
environment — all in one file format.

> "Org-mode is like discovering a whole new dimension of what an editor can be."
> — every Org-mode user

## What Org-mode Is

An `.org` file looks like this:

```org
#+TITLE: Lab Notebook — Predictomics Analysis
#+DATE: 2026-05-30

* TODO Re-run covariate correction
  SCHEDULED: <2026-06-01 Mon>
  :PROPERTIES:
  :TRAMP: /ssh:cluster:/home/giacomo/projects/predictomics
  :END:

  Need to fix the age/sex normalization. The OLS residuals
  show a batch effect in the combat output.

** Python code to check
   #+BEGIN_SRC python :results output
   import pandas as pd
   df = pd.read_csv("data/corrected_expression.csv")
   print(df.shape)
   print(df.iloc[:, :5].head())
   #+END_SRC

** R code for limma
   #+BEGIN_SRC R :results graphics :file figures/heatmap.png
   library(limma)
   library(pheatmap)
   # analysis here
   #+END_SRC

* DONE Write BITS 2026 abstract
  CLOSED: [2026-04-15 Wed]

* STARTED Kennedy's Disease clustering
  :LOGBOOK:
  - State "STARTED" from "TODO" [2026-05-20]
  :END:
```

This is one file that contains: tasks, deadlines, code, results, and notes.

## Org as a Lab Notebook

Our config (init-org.el) sets up:

```elisp
(setq org-directory "~/projects"
      org-default-notes-file "~/projects/notes.org"
      org-capture-templates
        '(("t" "Task" entry (file+headline "~/projects/notes.org" "Tasks")
           "* TODO %?\n  %i\n")
          ("n" "Lab Note" entry (file+headline "~/projects/notes.org" "Lab Notes")
           "* %?\n  %U\n  %i\n  %a")
          ("p" "Project Note" entry (file+olp+datetree "~/projects/projects.org")
           "* %?\n  %U\n  %i\n  %a")))
```

### Quick Capture (SPC o c)

Press `SPC o c` anywhere. You get a template menu:

- **t** → Task: quickly log a TODO
- **n** → Lab Note: timestamped note with link to current context
- **p** → Project Note: dated entry in a project tree

Notes capture the current file/line as a link (`%a`), so you can jump back.
If you capture while looking at a bug in `pipeline.py:142`, the note includes
`[[file:~/projects/scudo_regression/scudo_regression/pipeline.py::142]]`.

### Org Agenda (SPC o a)

The agenda shows everything you need to do:

```
Week-agenda (W22):
Monday     1 June 2026 W23
  projects/notes.org:   TODO Re-run covariate correction
  projects/notes.org:   STARTED Kennedy's Disease clustering
Tuesday    2 June 2026
  ...
```

Agenda scans all files in `org-agenda-files` (which we set to your project dirs).
Use `SPC o a n` for the agenda+TODO custom command.

## Org-babel: Literate Programming

This is revolutionary for bioinformatics. You can mix Python, R, and shell
in one file, pass data between them, and publish the whole thing as a paper.

```org
* Data Loading
  #+NAME: load_data
  #+BEGIN_SRC python :session :results none
  import pandas as pd
  rnaseq = pd.read_csv("data/expression.csv", index_col=0)
  clinical = pd.read_csv("data/clinical.csv", index_col=0)
  #+END_SRC

* Limma Normalization
  #+NAME: normalize
  #+BEGIN_SRC R :session :var data=load_data
  library(limma)
  # data is a dataframe passed from Python via Emacs
  # (Org-babel converts it transparently)
  normalized <- normalizeBetweenArrays(data)
  #+END_SRC

* Fit Model
  #+BEGIN_SRC python :session :var norm=normalize
  import statsmodels.api as sm
  # norm is now a pandas DataFrame from R
  X = sm.add_constant(norm.T)
  #+END_SRC
```

`C-c C-c` on a `#+BEGIN_SRC` block executes it. Results appear inline below.

### Languages Configured

Our config enables:

```elisp
(org-babel-do-load-languages
 'org-babel-load-languages
 '((python . t)
   (R . t)
   (shell . t)
   (emacs-lisp . t)))
```

### Remote Execution with TRAMP

You can execute code on your HPC cluster:

```org
#+BEGIN_SRC sh :dir /ssh:cluster:~/projects/predictomics :results output
module load python/3.10
python scripts/combat_normalization.py
#+END_SRC
```

The `:dir` header tells Org to run this on the remote host via TRAMP.
Output appears in a `*Org Babel Output*` buffer.

## TODO States

Our config defines:

```elisp
(setq org-todo-keywords
      '((sequence "TODO(t)" "STARTED(s)" "WAITING(w!)" "|" "DONE(d!)" "CANCELLED(c@)")))
```

| State | Key | Behavior |
|-------|-----|----------|
| TODO | `t` | Not started |
| STARTED | `s` | In progress |
| WAITING | `w` | Blocked, logs "WAITED" timestamp |
| DONE | `d` | Completed, logs closing time |
| CANCELLED | `c` | Abandoned, logs note |

Cycle with `SPC o t` / `C-c C-t`.

## Publishing

Org can export to:

- **LaTeX/PDF** → for papers, via `C-c C-e l L`
- **HTML** → for lab intranet, via `C-c C-e h H`
- **Markdown** → for GitHub README, via `C-c C-e m M`
- **iCalendar** → agenda events in your calendar
- **Beamer** → conference presentations (`#+BEAMER:` blocks)

Our config adds LaTeX support via `ox-latex` and `ox-html`.

## Org-attach

For bioinformatics, you often have data files attached to analysis notes.
`org-attach` (built-in) lets you attach files to an Org heading:

```
C-c C-a a   → attach a file (copies to data dir)
C-c C-a o   → open attachment
C-c C-a u   → attach from URL
```

Attachments go to `data/<heading-id>/` relative to the Org file.

## Linking

Org links work seamlessly with your workflow:

```org
[[file:pipeline.py::150]]        → jump to line 150
[[file:data/results.csv]]        → open CSV
[[elisp:consult-grep]]           → run an Emacs command
[[shell:ls -la data/]]           → run shell command, show output
[[info:org]]                     → open Org-mode manual
```

`C-c C-l` creates links. `C-c C-o` opens them.

## Try It

1. `SPC o c n` — capture a quick lab note about what you're working on
2. Type a title, then `C-c C-c` to save
3. `SPC o a` — see your agenda
4. `C-c C-t` on a TODO → cycle to STARTED
5. Open a `.org` file (there's one in `bi_scudo_regression/project.org`)
6. Press `<TAB>` on a heading → fold/unfold
7. `C-c C-c` on a `#+BEGIN_SRC python` block → execute it
8. `C-c C-e l o` → export to LaTeX and open PDF
