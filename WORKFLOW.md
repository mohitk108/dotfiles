# Shell and tmux workflow

Reference for the zsh + tmux configuration in this repo, restructured 2026-07-31.

## Overview

The shell config was a single 490-line `~/.zshrc` that lived outside this repo, so
none of it reached the second machine. It is now split by topic under
`~/.config/zsh/conf.d/`, loaded via `ZDOTDIR`, with credentials in a gitignored
file. tmux gained session-per-repo switching, a lazygit and scratch popup, and
session persistence.

Design was driven by measured usage, not preference: 8,612 lines of shell history
showed 950 `git` invocations, ~490 `kubectl`, 359 `cd` across 27 repos, and
40-character pod names retyped 3–6 times each.

The first pass over-shot — it added 23 aliases, 13 functions, 19 bindings and 9
tools. A second pass cut everything that measured usage did not support: see
[Removed](#removed). What survives is either used, or protects you without needing
to be used (secrets handling, session persistence, `rerere`).

Two things are deliberately unchanged: the `PS1` prompt (byte-identical) and every
pre-existing alias and keybinding except those noted under
[Removed](#removed).

---

## Architecture

`~/.zshenv` sets `ZDOTDIR="$HOME/.config/zsh"`. It is the only startup file zsh
reads from `$HOME` before `ZDOTDIR` applies, so the pointer must live there.

`~/.config/zsh/.zshrc` sources `conf.d/*.zsh` in filename order, then the secrets
file. Adding a numbered file is sufficient; the loader needs no edit.

| File | Contents |
| ---- | -------- |
| `00-options.zsh` | `setopt`, history sizing, `PATH`, `$EDITOR` |
| `10-prompt.zsh` | `PS1`, copied verbatim from the original |
| `20-completion.zsh` | `compinit`, completion `zstyle`s |
| `30-tools.zsh` | fzf, zoxide, atuin, nvm, zsh plugins |
| `40-git.zsh` | git aliases, fzf branch pickers |
| `50-kube.zsh` | kube aliases, stern tail, job delete |
| `60-aibound.zsh` | port-forwards, DB tunnels, service helpers |
| `70-misc.zsh` | navigation, editors, klogz |

Load order inside `30-tools.zsh` is load-bearing:

1. fzf, zoxide, atuin — each claims keybindings.
2. `zsh-autosuggestions`, then `zsh-history-substring-search`.
3. Up/Down re-bound to history-substring-search, reclaiming them from atuin and fzf.
4. `zsh-syntax-highlighting` **last** — it wraps the ZLE widgets the others install.

`PATH` is deduplicated in `.zshrc` *after* all files load, because
`~/.config/envman/PATH.env` prepends to `PATH` as a raw string rather than via the
`path` array. Deduping at the end catches such additions regardless of load order.

---

## Design decisions

**`ZDOTDIR` instead of symlinking `~/.zshrc`.** A symlink works but leaves the
canonical path ambiguous. `ZDOTDIR` makes `~/.config/zsh` unambiguously the
config root. `~/.zshrc` is retained as a 4-line shim because tools and docs
source that path directly.

**Credentials in a single `.zshrc.secrets`.** The variables are used globally, not
per-repo, so one gitignored file (`chmod 600`) fits. direnv was tried and removed:
with no `.envrc` anywhere it hooked every `cd` to do nothing.

**Prompt untouched, cluster context in the tmux status bar.** Five kube contexts
exist and one is prod, so which cluster is active must be visible. Putting that in
the status bar rather than `PS1` keeps the prompt unmodified.

**Context aliases instead of `kubectx` wrappers.** kubectx v0.11.0 (Go build)
already opens an fzf picker when called with no arguments, so a wrapper adds
nothing. The real problem was 60-character GKE ARNs, fixed by renaming the
contexts once — which also makes the status bar readable.

**A sessionizer script rather than `sesh`.** `sesh` is installed, but the script
needs no config file and targets these exact repo roots. Swap it in if
zoxide-ranked session ordering becomes worth a config file.

**tmux plugins are gitignored.** They were tracked as gitlinks (mode 160000) with
no `.gitmodules`, so a fresh clone produced empty, broken plugin directories.
`tmux.conf` declares every plugin, so `prefix + I` is the reproducible source of
truth.

**Full catppuccin theming left off.** The plugin is on disk and would override the
transparent background and centred window list already in use. Enable by
uncommenting two lines in `tmux.conf`.

---

## Guided tour

In rough order of payoff. Run `exec zsh` first.

### 1. Session per repo

`prefix + f` lists all 31 repo roots with branch, dirty-file count, and recent
commits in the preview. Selecting one attaches to that repo's session or creates
it with the working directory set. `Ctrl-O` does the same from the shell prompt.

`prefix + F` switches between live sessions only. `prefix + X` kills one.

Sessions now survive reboots: tmux-continuum saves every 15 minutes and restores
on start, including pane working directories.

### 2. Stop typing pod names

```sh
kl siem-jamf          # tail every matching pod at once, via stern
kjd                   # multi-select job delete, with confirmation
```

`kl` takes a regex, so `kl siem-` covers every connector at once. Namespace
defaults to the current one. For a single pod with capture to `~/logs`, your own
`klogz klf` already does pod-picker → stream → capture.

### 3. Deep directories

zoxide has been recording every `cd` all along — around 90 directories ranked by
frequency, growing as you work. The sessionizer covers repo roots; zoxide covers
paths inside them:

```sh
z mdm      z v1.1      z jamf      z k8s      z disc      zi   # fzf the full list
```

### 4. Git

`gsw` with no argument lists branches newest-first with a commit preview, then
switches. `gbd` multi-selects branches to delete and refuses to drop unmerged
work. `Ctrl-G` or `prefix + g` opens lazygit.

Diffs now render through delta. `rerere` is on, so a conflict resolved once
replays automatically on later rebases.

### 5. History

`Ctrl-R` is atuin, with your 8,542 imported commands searchable full-text. Up and
Down still do prefix-substring search exactly as before.

### 6. Popups

`prefix + g` lazygit over the current repo · `prefix + Enter` persistent scratch
shell, for one-off commands that would otherwise cost a split.

---

## Reference

### tmux — added

| Key | Action |
| --- | ------ |
| `prefix f` / `F` / `X` | sessionizer · live sessions · kill session |
| `prefix g` | lazygit popup over the current repo |
| `prefix Enter` | persistent scratch shell popup |
| `prefix \|` / `-` | split vertical / horizontal, keeping cwd |
| `M-H/J/K/L` | resize pane (repeatable) |
| `M-,` | rename window |
| `prefix Space` / `m` / `M` | cycle layout · mark pane · clear mark |
| `prefix /` | copy mode, searching backwards |
| copy mode | `v` select · `y` yank · `C-v` rectangle · `H`/`L` line ends |

Unchanged: `M-h/j/k/l` pane navigation, `M-1`–`M-9`, `` M-` ``, `M-t`, `M-w`,
`prefix r`.

### zsh keys

| Key | Bound to | Note |
| --- | -------- | ---- |
| `Ctrl-F` | `finder` | pre-existing; do not reuse |
| `Ctrl-O` | sessionizer | `Ctrl-F` was taken |
| `Ctrl-G` | lazygit | |
| `Ctrl-R` | atuin search | |
| `Ctrl-T` / `Alt-C` | fzf file / cd | never worked before |
| Up / Down | history-substring-search | unchanged behaviour |
| `Ctrl-X e` | edit command line in `$EDITOR` | pre-existing |

### kube

| Command | Purpose |
| ------- | ------- |
| `kl <regex>` | stern-tail all matching pods |
| `kjd` | fzf multi-select job delete, with confirmation |
| `kx` / `kn` | `kubectx` / `kubens` (both fzf with no args) |

Contexts are now `poc`, `staging`, `prod`, `dev`, `aks-test`.

Unchanged: `kc`, `kcl`, `kgp`, `kj`, `pfwd`, the `*pfwd` forwards,
`port-forward-all`, `port-forward-status`, `port-forward-stop`, `all-db-up`,
`all-db-down`, `all-db-status`.

### git

`gc` `gcm` `gca` `gco` `gp` `gpf` `gd` `gds` `ga` `gaa` `gst` `gsp` `grb` `gcp`
`gwt` `glg` `lzg`, plus `gsw` and `gbd` above. Unchanged: `g` `gs` `gl` `gf` `gb`
`pipeline`.

### Other

`bat` backs the `Ctrl-T` preview; `cat` is deliberately left as the real `cat`.
`sesh` and `tv` (television) are installed but unwired — run them directly if you
want them.

---

## Configuration

| Setting | Value | Description |
| ------- | ----- | ----------- |
| `HISTSIZE` / `SAVEHIST` | 200000 | was 10000; atuin improves with depth |
| `history-limit` (tmux) | 50000 | was 2000 |
| `escape-time` | 0 | was 500ms — the source of Esc lag in nvim |
| `@continuum-save-interval` | 15 | minutes between session saves |
| `BAT_THEME` | Catppuccin Mocha | |
| `KLOGZ_DIR` | `~/logs` | |

Machine-specific values go in `~/.config/zsh/.zshrc.local` (gitignored).

---

## Security

Credentials live in `~/.config/zsh/.zshrc.secrets`, `chmod 600`, gitignored:
`GITLAB_TOKEN`, `PGPASSWORD`, `POC_DB`, `STAGING_DB`, `PGWEB_URL`.

`gcloud/` and most of `github-copilot/` are gitignored. Both held live OAuth
material — a GCP refresh token in `application_default_credentials.json`, a GitHub
token in `apps.json`, and a `TOKEN` field in `intellij/mcp.json`. 691 such files
were staged in an unpushed commit and were removed before it reached GitHub. Only
`versions.json` and the `intellij/*.md` instruction files are tracked.

`PROD_DB` was removed: it duplicated `STAGING_DB` and no prod tunnel exists. The
`proddb` alias is now `stagingdb`, since it connects to `bastion-staging` in
project `aibound-staging`; `proddb` remains as a warning shim.

**Outstanding:** `GITLAB_TOKEN` sat in plaintext for an extended period and should
be rotated in GitLab, then updated in `.zshrc.secrets`.

---

## Removed

| Removed | Replacement | Reason |
| ------- | ----------- | ------ |
Pre-existing things replaced:

| Removed | Replacement | Reason |
| ------- | ----------- | ------ |
| `gda` | `gbd` | force-deleted every non-`main` branch with `-D`, no confirmation |
| `proddb` alias | `stagingdb` | it never pointed at prod |
| `rds` alias | `rds` function | `run_discovery.sh` no longer exists on this machine |
| 145 commented lines | `~/.config/zsh/attic/` | superseded by the `klogz` binary |

Additions from the first pass, cut on 2026-07-31 for lack of evidence:

| Cut | Evidence |
| --- | -------- |
| `gum`, `direnv`, `yazi` (uninstalled) | gum wired into nothing; direnv had no `.envrc` to act on; yazi appeared once in 8,612 lines |
| `y()`, `alias cat`, `catp` | followed the yazi removal; aliasing `cat` was an unrequested change to a core command |
| `klp`, `kex`, `kdesc`, `kpf` | `klp` duplicated `klogz klf`; the rest were speculative |
| `prefix k`/`t` popups, `prefix u` + `tmux-fzf-url` | k9s 5, btop 1 invocations ever; `prefix t` is tmux's clock again |
| `tmux-cpu`, `tmux-battery` | `status-right` was empty by choice; only the kube-context indicator earns the space |

Uninstalling those three also let Homebrew autoremove its `bash` 5.x, so
`#!/usr/bin/env bash` scripts now run under macOS bash 3.2. Both scripts in
`tmux/scripts/` were checked against it.

---

## Limitations

- `run_discovery.sh` is gone from this machine. `rds` reports where it looked.
- Fresh clone requires `prefix + I` to install tmux plugins, and `.zshrc.secrets`
  must be recreated by hand.
- atuin history is local until `atuin register` enables sync.
- `~/.config/zsh/attic/` is gitignored, so pre-restructure backups do not sync.
- nvim has no tmux integration, so `vim-tmux-navigator` was not added; pane
  navigation inside nvim splits still differs from tmux panes.
- `sesh` and `television` are installed but wired into nothing; the sessionizer
  uses a plain script instead. Uninstall them if they stay unused.
- Scripts in `tmux/scripts/` must stay bash 3.2-compatible — Homebrew's bash was
  autoremoved, so no bash 4+ features (associative arrays, `mapfile`).

---

## Troubleshooting

```sh
zsh -n ~/.config/zsh/conf.d/40-git.zsh      # syntax-check one file
zsh -i -c exit                              # must exit 0, print nothing
for i in 1 2 3; do /usr/bin/time zsh -i -c exit; done   # expect 0.10–0.15s
tmux list-keys | grep -c yank               # non-zero proves TPM loaded
tmux source-file ~/.config/tmux/tmux.conf   # reload without restarting
```

Pre-restructure originals are in `~/.config/zsh/attic/`:
`zshrc.pre-restructure-2026-07-31` (sha `0978442831d7…`),
`tmux.conf.pre-restructure-2026-07-31`, `gitconfig.pre-restructure-2026-07-31`.

To roll back the shell entirely: `cp attic/zshrc.pre-restructure-2026-07-31
~/.zshrc` and remove the `ZDOTDIR` line from `~/.zshenv`.
