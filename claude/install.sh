#!/usr/bin/env bash
# Link this tracked Claude Code config into ~/.claude.
#
# Run once per machine after cloning the dotfiles repo. Idempotent — safe to
# re-run any time, and re-running is also the repair step (see below).
#
# What is NOT linked, on purpose:
#   settings.local.json  machine-specific permission overrides
#   projects/ sessions/ history.jsonl shell-snapshots/ file-history/ paste-cache/
#                        ~93MB of per-machine state, not config

set -uo pipefail

REPO="$HOME/.config/claude"
DEST="$HOME/.claude"

[[ -d "$REPO" ]] || { echo "install.sh: $REPO not found" >&2; exit 1; }
mkdir -p "$DEST"

for name in CLAUDE.md commands settings.json; do
  src="$REPO/$name"
  dst="$DEST/$name"

  [[ -e "$src" ]] || { echo "  skip    $name (not in repo)"; continue; }

  # Already correct.
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    echo "  ok      $name"
    continue
  fi

  # A regular file where a symlink belongs. For settings.json this is the
  # expected failure: Claude Code rewrites that file when you change the model,
  # theme, or permissions, and an atomic write (temp file + rename) replaces the
  # symlink with a regular file. The live file then holds the newer content
  # while the repo copy silently goes stale. The live file wins; the repo copy
  # is kept as a .bak so nothing is thrown away.
  if [[ -f "$dst" && ! -L "$dst" ]]; then
    if cmp -s "$dst" "$src"; then
      rm -f "$dst"
      echo "  relink  $name (was a plain file, content identical)"
    else
      cp "$src" "$src.bak.$(date +%Y%m%d%H%M%S)"
      cp "$dst" "$src"
      rm -f "$dst"
      echo "  ADOPTED $name (live copy was newer; previous repo copy saved as .bak)"
    fi
  elif [[ -d "$dst" && ! -L "$dst" ]]; then
    echo "  SKIP    $name — real directory at $dst, move or remove it first" >&2
    continue
  else
    rm -f "$dst"
  fi

  ln -s "$src" "$dst"
  echo "  linked  $name"
done

# statusLine.command is an absolute path on purpose: it is executed through a
# shell, but relying on ~ expansion would fail silently (a blank status line with
# no error). Absolute means a wrong path is at least detectable — here.
sl=$(sed -n 's/.*"command": "\(.*statusline\.sh\)".*/\1/p' "$REPO/settings.json" 2>/dev/null | head -1)
if [[ -n "$sl" && ! -x "$sl" ]]; then
  echo
  echo "  WARN  statusLine points at $sl, which is not executable here." >&2
  echo "        This machine's \$HOME differs. Fix with:" >&2
  echo "        sed -i '' \"s|$sl|\$HOME/.config/claude/statusline.sh|\" $REPO/settings.json" >&2
  echo "        chmod +x \$HOME/.config/claude/statusline.sh" >&2
fi

echo
echo "Verify with:  claude -p 'name one slash command you can see'"
