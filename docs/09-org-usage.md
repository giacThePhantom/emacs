# 09: Org-mode — Organize PhD, Startup, Docs & Events

Your org-mode setup is built for four domains: **PhD**, **Startup**,
**Documentation**, and **Events**. Everything lives under `~/org/`.

## Quick Start

| What | How |
|------|-----|
| Capture a task | `SPC o c` → pick a template |
| See your agenda | `SPC o a` |
| Toggle TODO state | `SPC o t` or `C-c C-t` |
| Open an org file | `SPC f f` → `~/org/` |

## Directory Layout

```
~/org/
├── inbox.org               # Quick captures land here
├── phd/
│   ├── index.org           # PhD tasks & project overview
│   └── research-log.org    # Dated research entries
├── startup/
│   └── tasks.org           # Startup tasks & roadmap
├── docs/
│   └── index.org           # Documentation notes
├── journal/
│   ├── journal.org         # Daily journal entries
│   └── meetings.org        # Meeting notes (datetree)
├── events/
│   └── log.org             # Event archive (conferences, talks)
├── roam/                   # Org-roam notes (linked)
│   └── daily/
└── archive/
    └── done.org            # Archived/refiled items
```

## Capture Templates (`SPC o c`)

| Key | Template | Target | Use case |
|-----|----------|--------|----------|
| `t` | Task | `inbox.org` | Quick TODO, refile later |
| `p` | PhD Task | `phd/index.org` | With scheduled date |
| `s` | Startup Task | `startup/tasks.org` | With scheduled date |
| `m` | Meeting | `journal/meetings.org` | Attendees + datetree |
| `r` | Research Log | `phd/research-log.org` | Datetree + context link |
| `e` | Event | `events/log.org` | Past event with date |
| `d` | Documentation | `docs/index.org` | Snippet with source link |
| `j` | Journal | `journal/journal.org` | Datetree entry |

**Workflow**: `SPC o c` → press the key letter → fill in the prompt →
`C-c C-c` to save. If you captured to `inbox.org`, process it later
with `SPC o r` (refile) to move it to the right file.

## Keybindings

All org commands use the `SPC o` prefix:

### Tasks & State

| Key | Command | What it does |
|-----|---------|--------------|
| `SPC o a` | `org-agenda` | Show agenda (tasks with dates) |
| `SPC o c` | `org-capture` | Capture a task/note/event |
| `SPC o t` | `org-todo` | Cycle TODO → STARTED → WAITING → DONE |
| `SPC o d` | `org-deadline` | Set a deadline on the current heading |
| `SPC o s` | `org-schedule` | Schedule the current heading |
| `SPC o p` | `org-priority` | Set priority (A/B/C) |
| `SPC o r` | `org-refile` | Move heading to another file |

### Clocking

| Key | Command | What it does |
|-----|---------|--------------|
| `SPC o i` | `org-clock-in` | Start clocking time on a task |
| `SPC o o` | `org-clock-out` | Stop clocking |

### Links & Export

| Key | Command | What it does |
|-----|---------|--------------|
| `SPC o l` | `org-store-link` | Store link to current location |
| `SPC o x` | `org-export-dispatch` | Export menu (PDF, HTML, Markdown) |

### Org-roam

| Key | Command | What it does |
|-----|---------|--------------|
| `SPC o f` | `org-roam-node-find` | Search and open a roam note |
| `SPC o n` | `org-roam-node-insert` | Insert a link to a roam note |

### Journal

| Key | Command | What it does |
|-----|---------|--------------|
| `SPC o j` | `org-journal-new-entry` | Write today's journal entry |

### In-file keybindings (when editing `.org` files)

| Key | What it does |
|-----|--------------|
| `TAB` | Cycle heading visibility (fold/unfold) |
| `S-TAB` | Global cycle (fold all / unfold all) |
| `C-c C-c` | Execute code block / update checkbox / finish capture |
| `C-c C-t` | Cycle TODO state (same as `SPC o t`) |
| `C-c C-q` | Set tags on current heading |
| `C-c C-e` | Export menu (same as `SPC o x`) |
| `C-c C-l` | Insert a link |
| `C-c C-o` | Open a link at point |

## TODO States

```
TODO(t) ──→ STARTED(s) ──→ WAITING(w) ──→ DONE(d)
                                │
                                └──→ CANCELLED(c)

IDEA(i) ──→ ABANDONED(x)
```

- **TODO** (yellow): not started
- **STARTED** (blue): actively working
- **WAITING** (peach): blocked, waiting on something
- **DONE** (green): completed (timestamp logged)
- **CANCELLED** (gray): abandoned (timestamp logged)
- **IDEA** (mauve): concept, may or may not do
- **ABANDONED** (dark gray): decided not to pursue

Cycle with `SPC o t` or `C-c C-t`. Add `@` after WAITING to record a
note when entering that state. Use `!` after DONE to record a closing
timestamp automatically.

## Daily Workflow

### Morning
1. `SPC o a` → review today's agenda (scheduled + deadlines)
2. `SPC o c j` → write a brief journal entry for today

### During the day
3. `SPC o c t` → quick task capture for anything that comes up
4. `SPC o i` → clock in on what you're working on
5. `SPC o o` → clock out when interrupted or done

### Evening / weekly review
6. Process inbox: open `~/org/inbox.org`, `SPC o r` each item to refile
7. `SPC o c d` → capture documentation for anything you learned
8. Archive done items: `C-c C-x C-s` on done headings

## Tags

Tags help filter tasks in the agenda.

| Tag | Context | Key |
|-----|---------|-----|
| `:phd:` | PhD-related | `p` |
| `:startup:` | Startup-related | `s` |
| `:personal:` | Personal/life | `l` |
| `:meeting:` | Meeting note | `m` |
| `:reading:` | Paper/book to read | `r` |
| `:writing:` | Writing task | `w` |
| `:admin:` | Administrative | `a` |
| `:email:` | Email to send/reply | `e` |

Set tags with `C-c C-q` on a heading.

## Export

Export your org files to polished formats with `SPC o x`:

| Format | Key sequence | Use |
|--------|-------------|-----|
| LaTeX PDF | `l o` | Papers, formal documents |
| HTML | `h h` | Internal docs, web |
| Markdown | `m m` | GitHub README, docs |
| iCalendar | `i c` | Calendar events |
| Ascii | `a a` | Plain text |
| OpenDocument | `o o` | LibreOffice |

The setup includes `ox-latex` (with proper LaTeX config), `ox-md`
(Markdown export), and `ox-html` (HTML export).

## Quick Reference: First-Time Setup

After installing the packages (first Emacs restart with new config):

```
  Package         │ Status
 ─────────────────┼────────────────────
  org             │ built-in (Emacs 30)
  org-modern      │ straight install    ─ modern UI
  org-superstar   │ straight install    ─ pretty bullets
  org-roam        │ straight install    ─ linked notes
  org-journal     │ straight install    ─ daily journal
  htmlize         │ straight install    ─ HTML export
```

On first launch straight.el will clone and compile these automatically.
No manual steps needed.

## Cheat Sheet (one-liners)

```elisp
;; ── Open files quickly ──
SPC f f ~/org/inbox.org
SPC f f ~/org/phd/index.org
SPC f f ~/org/startup/tasks.org
SPC f f ~/org/events/log.org

;; ── Capture ──
SPC o c t   → TODO task
SPC o c r   → research log entry
SPC o c e   → event entry
SPC o c d   → documentation note

;; ── Agenda views ──
SPC o a a   → week agenda (scheduled + deadlines)
SPC o a t   → list of all TODOs
SPC o a m   → match by tag (:phd: or :startup:)

;; ── On a heading ──
SPC o t     → cycle TODO state
SPC o d     → add deadline
SPC o s     → add scheduled date
SPC o p     → set priority [#A]
C-c C-q     → set tags
C-c C-x C-s → archive heading
```
