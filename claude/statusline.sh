#!/usr/bin/env bash
# Claude Code status line.
#
#   ~/Work/aibound/discovery  main*  Opus 5  ctx 68%  poc
#
# Field names below are taken from the CLI's own payload constructor (v2.1.223),
# not guessed:
#   .workspace.current_dir
#   .model.display_name
#   .context_window.remaining_percentage   (also: used_percentage,
#                                           context_window_size, total_input_tokens)
#   .cost.total_cost_usd, .rate_limits.five_hour.used_percentage  (available, unused)
#
# Runs on every status refresh (debounced ~300ms), so it stays cheap: one jq, one
# git, one awk. No kubectl — that costs ~80ms per call.
# Must remain bash 3.2-compatible: Homebrew's bash 5 was removed from this machine.

set -uo pipefail

IN=$(cat)

# One jq pass for everything needed. Tab-separated so empty fields survive.
IFS=$'\t' read -r DIR MODEL CTX_REMAIN <<EOF
$(printf '%s' "$IN" | jq -r '[
  (.workspace.current_dir // .cwd // ""),
  (.model.display_name // ""),
  (.context_window.remaining_percentage // "")
] | @tsv' 2>/dev/null)
EOF

R=$'\033[0m'; DIM=$'\033[2m'; BLU=$'\033[34m'; GRN=$'\033[32m'
YEL=$'\033[33m'; RED=$'\033[1;31m'; CYN=$'\033[36m'; MAG=$'\033[35m'

out=""
# $1 = raw value (emptiness test), $2 = decorated text. Testing the decorated
# string instead would treat a colour-code-only segment as non-empty and leave a
# stray separator behind.
add() { [[ -n "$1" ]] && out+="${out:+  }$2"; }

# ─── cwd, ~-shortened ───────────────────────────────────────────────────
if [[ -n "$DIR" ]]; then
  # Replacement text is literal here — a backslash-escaped ~ would print as "\~".
  TILDE='~'
  add "$DIR" "${BLU}${DIR/#$HOME/$TILDE}${R}"
fi

# ─── git branch + dirty marker ──────────────────────────────────────────
# ONE git invocation for both branch and dirty state: porcelain=v2 --branch
# prints "# branch.head <name>" plus a line per changed entry. Three separate
# calls (rev-parse, symbolic-ref, status) cost ~120ms; this is ~43ms, and this
# script runs on every status refresh.
#
# --no-optional-locks so a refresh never contends with a real git command for
# index.lock. Untracked files are ignored — in these repos they're usually build
# output, which would pin the marker on permanently.
if [[ -n "$DIR" ]]; then
  gitinfo=$(git -C "$DIR" --no-optional-locks status --porcelain=v2 --branch \
              --untracked-files=no 2>/dev/null | awk '
    /^# branch\.head /  { b = $3 }
    /^# branch\.oid /   { o = substr($3, 1, 7) }
    /^[12u] /           { d = "*" }
    END { if (b == "(detached)") b = o; printf "%s%s", b, d }')
  add "$gitinfo" "${MAG}${gitinfo}${R}"
fi

# ─── model ──────────────────────────────────────────────────────────────
add "$MODEL" "${DIM}${MODEL}${R}"

# ─── context remaining ──────────────────────────────────────────────────
# Green while there's room, yellow under 30%, red under 15% — the point is to
# notice compaction coming before it happens.
if [[ -n "$CTX_REMAIN" ]]; then
  pct=${CTX_REMAIN%%.*}
  [[ -z "$pct" ]] && pct=0
  if   (( pct < 15 )); then c="$RED"
  elif (( pct < 30 )); then c="$YEL"
  else                      c="$GRN"
  fi
  add "$pct" "${c}ctx ${pct}%${R}"
fi

# ─── kube context ───────────────────────────────────────────────────────
# Same parse as ~/.config/tmux/scripts/kube-context.sh: awk over the config
# file rather than shelling out to kubectl.
cfg="${KUBECONFIG:-$HOME/.kube/config}"; cfg="${cfg%%:*}"
if [[ -r "$cfg" ]]; then
  kctx=$(awk '/^current-context:/ { print $2; exit }' "$cfg" 2>/dev/null | tr -d '"')
  if [[ -n "$kctx" ]]; then
    case "$kctx" in
      *prod*) add "$kctx" "${RED}${kctx}${R}" ;;
      *stag*) add "$kctx" "${YEL}${kctx}${R}" ;;
      *)      add "$kctx" "${CYN}${kctx}${R}" ;;
    esac
  fi
fi

printf '%s' "$out"
