# 10: Email Setup (mu4e + OAuth2)

## Architecture

```
Google G Suite         mbsync           Maildir          mu              mu4e
(IMAP/SMTP)  ─────▶  (sync)  ─────▶   ~/Mail/  ────▶  (index)  ────▶  (Emacs)
                  ▲                                                         │
                  │ OAuth2 SASL token                                       │ send
                  │                                                         ▼
              mu-oauth2.py ─────────────────────────────────────────▶  msmtp (SMTP)
```

| Component | Role |
|-----------|------|
| `mbsync` (isync) | Bidirectional IMAP sync → local Maildir |
| `mu` | Fast search index over Maildir |
| `mu4e` | Emacs email client (part of mu) |
| `msmtp` | Lightweight SMTP client for sending |
| `mu-oauth2.py` | Handles OAuth2 browser auth + token refresh |
| `~/.local/lib/sasl2/libxoauth2.so` | Cyrus SASL XOAUTH2 plugin for mbsync |
| `pass` (password-store) | Stores refresh token |

## Key Files

| File | Purpose |
|------|---------|
| `~/.mbsyncrc` | IMAP sync config |
| `~/.config/msmtp/config` | SMTP send config |
| `~/.local/bin/mu-oauth2.py` | OAuth2 helper script |
| `lisp/init-mail.el` | mu4e Emacs config |
| `lisp/init-org.el` | GTD capture templates for email |

## First-Time Setup

### OAuth2 Authorization

Run once per account to get a refresh token:

```sh
mu-oauth2.py <account> --authorize
# e.g. mu-oauth2.py unitn --authorize
```

Opens browser, login to Google, approve. Token stored in `pass` as `mail/<account>-oauth2-refresh-token`.

### Override Credentials (optional)

Built-in uses Thunderbird community OAuth2 client ID. For custom Google Cloud project:

```sh
pass insert mail/<account>-oauth2-client-id
pass insert mail/<account>-oauth2-client-secret
```

## Daily Usage

### In Emacs

| Keybinding | Action |
|-----------|--------|
| `SPC o m` | Open mu4e main view |
| `SPC o M` | Compose new email |
| `j` (evil) | Select bookmark in mu4e |
| `i` | Mark as read |
| `u` | Mark as unread |
| `*` | Flag (GTD task) |
| `x` | Execute mark |
| `S` | Shift dates (org integration) |
| `RET` | Open message |
| `C-c C-c` | Send drafted email |
| `q` | Quit mu4e |

### Sync Mail

```sh
# Manual sync
SASL_PATH=$HOME/.local/lib/sasl2/ mbsync <channel>
# e.g. SASL_PATH=$HOME/.local/lib/sasl2/ mbsync unitn-channel

# Re-index (run after sync)
mu index
```

Automatic: mu4e runs `mbsync` every 300s (configurable in `init-mail.el`).

### Search

mu queries in mu4e header search (`s`):

| Query | Finds |
|-------|-------|
| `subject:hello` | Subject contains "hello" |
| `from:user@` | From specific address |
| `date:today..now` | Today's mail |
| `date:7d..now` | Last week |
| `flag:unread` | Unread mail |
| `flag:flagged` | Flagged (GTD tasks) |
| `maildir:/Inbox` | Only Inbox |
| `attachment:true` | Has attachment |
| `size:1m..5m` | 1–5 MB messages |

Combine: `flag:unread AND maildir:/Inbox`

Built-in bookmarks (press `j` then key):

| Key | Bookmark |
|-----|----------|
| `i` | Unread Inbox |
| `t` | Today |
| `w` | This week |
| `f` | Flagged |
| `a` | With attachments |

## GTD Integration

### Capture from Email

In mu4e headers or view:

1. Navigate to message
2. Press `M-x mu4e-action-capture-task` (or use action key)
3. Org capture template opens with email link pre-filled

Configured capture templates in `init-org.el`:

| Template | Description |
|----------|-------------|
| `E` (Email to Task) | TODO with link to email |
| `N` (Email to Note) | Note with link to email |

### Flagged Mail as Tasks

Emails flagged with `*` in mu4e correspond to org GTD tasks. The header view shows "Flag view — GTD active" when filtering flagged mail.

## Troubleshooting

### "No refresh token" / Token expired

Re-authorize:

```sh
mu-oauth2.py unitn --authorize
```

Refresh tokens from an "unverified" app expire after 7 days. Re-run authorization periodically.

### "SASL mechanism XOAUTH2 not available"

Cyrus SASL plugin missing. Verify:

```sh
ls ~/.local/lib/sasl2/libxoauth2.so
SASL_PATH=$HOME/.local/lib/sasl2/ mbsync unitn-channel
```

### mbsync authentication fails

1. Check access token works:
   ```sh
   mu-oauth2.py unitn --access-token | head -c 50; echo
   ```
2. Test mbsync with full verbose:
   ```sh
   SASL_PATH=$HOME/.local/lib/sasl2/ mbsync -V unitn-channel
   ```

### msmtp send fails

```sh
echo "Subject: test" | msmtp -a unitn -v you@example.com
```

If failure persists, check `~/.cache/msmtp/msmtp.log`.

### Port 8080 in use (during --authorize)

The script now uses dynamic port allocation (port 0). Kill stale processes:

```sh
kill $(lsof -ti:8080) 2>/dev/null
```

## Adding Another Account

1. Add IMAP/SMTP credentials in `mu-oauth2.py` (extend `get_user` + `get_credentials`)
2. Create mbsync channel:
   ```
   IMAPAccount other
   Host ...
   User ...
   PassCmd "/home/giacomo/.local/bin/mu-oauth2.py other --access-token"
   AuthMechs XOAUTH2
   TLSType IMAPS
   CertificateFile /etc/ssl/certs/ca-certificates.crt

   IMAPStore other-remote
   Account other

   MaildirStore other-local
   Subfolders Verbatim
   Path ~/Mail/
   Inbox ~/Mail/Inbox

   Channel other-channel
   Far :other-remote:
   Near :other-local:
   Patterns *
   SyncState *
   Create Both
   ```
3. Add msmtp account in `~/.config/msmtp/config`:
   ```
   account other
   host ...
   port ...
   from ...
   user ...
   passwordeval /home/giacomo/.local/bin/mu-oauth2.py other --access-token
   auth plain
   tls_starttls on
   ```
4. Add mu4e context in `init-mail.el` (copy the `unitn` context block, change fields)
5. Run `mu-oauth2.py other --authorize`
6. Sync + index

## Environment Required

Running from shell:

```sh
export SASL_PATH="$HOME/.local/lib/sasl2/"
export PATH="$PATH:$HOME/.local/bin"
```

Running from Emacs: already set in `init.el` via `(setenv ...)`.
