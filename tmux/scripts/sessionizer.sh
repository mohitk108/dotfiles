#!/usr/bin/env bash
# Jump to a repo as its own tmux session.
#
# Bound to `prefix + f` in tmux.conf and to ^O at the zsh prompt (^F is taken
# by the `finder` widget in ~/.config/zsh/conf.d/70-misc.zsh).
#
# Covers repo *roots*. Deep paths inside a repo are zoxide's job: `z v1.1`,
# `z jamf`, `z mdm`.

set -uo pipefail

# Roots whose immediate children are projects.
ROOTS=(
  "$HOME/Work/aibound"
  "$HOME/Work/aibound/nucleus-engine"
  "$HOME/Work"
)

if [[ $# -eq 1 ]]; then
  selected="$1"
else
  # --min-depth/--max-depth 1 => immediate children only, so we get repo roots
  # rather than every directory beneath them.
  existing_roots=()
  for r in "${ROOTS[@]}"; do
    [[ -d "$r" ]] && existing_roots+=("$r")
  done

  selected=$(
    {
      fd --type d --min-depth 1 --max-depth 1 . "${existing_roots[@]}" 2>/dev/null
      # Config lives one level up from the repos but is worth a session.
      printf '%s\n' "$HOME/.config"
    } \
      | sed -e "s|^$HOME/||" -e 's|/$||' \
      | sort -u \
      | fzf --prompt='session > ' \
            --height=80% \
            --preview "cd \"$HOME/{}\" 2>/dev/null || exit 0
                       if git rev-parse --git-dir >/dev/null 2>&1; then
                         printf 'branch: %s\n' \"\$(git branch --show-current 2>/dev/null || echo detached)\"
                         printf 'dirty : %s file(s)\n\n' \"\$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')\"
                         git log --oneline --decorate -12 2>/dev/null
                       else
                         echo '(not a git repo)'; echo
                         ls -A
                       fi" \
            --preview-window=right:58%
  )
  # fzf printed a $HOME-relative path; put it back.
  [[ -n "$selected" ]] && selected="$HOME/$selected"
fi

[[ -z "$selected" ]] && exit 0
[[ -d "$selected" ]] || { printf 'sessionizer: no such directory: %s\n' "$selected" >&2; exit 1; }

# tmux session names cannot contain . or :
session_name=$(basename "$selected" | tr '.:' '__')

# Not inside tmux and no server running at all -> plain new session.
if [[ -z "${TMUX:-}" ]] && ! pgrep -x tmux >/dev/null 2>&1; then
  exec tmux new-session -s "$session_name" -c "$selected"
fi

# Create it detached if it isn't already there.
#
# Deliberately NOT using `tmux has-session`: tmux's target resolution can
# resolve an unknown name to the *current* session (verified — `has-session
# -t=sirius-portal` returned success while no such session existed, and
# `display-message -t sirius-portal` reported session 0). That silently skipped
# session creation. An exact match against the session list has no such
# ambiguity, and -x -F also avoids prefix-matching `discovery` against
# `discovery-scripts`.
if ! tmux list-sessions -F '#{session_name}' 2>/dev/null | grep -qxF "$session_name"; then
  tmux new-session -ds "$session_name" -c "$selected"
fi

if [[ -z "${TMUX:-}" ]]; then
  exec tmux attach-session -t "$session_name"
else
  exec tmux switch-client -t "$session_name"
fi
