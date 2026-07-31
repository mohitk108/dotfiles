#!/usr/bin/env bash
# Print the current kube context for the tmux status bar, red when it's prod.
#
# Parses ~/.kube/config directly instead of shelling out to `kubectl config
# current-context` (~80ms): this runs on every status refresh, and awk on a
# text file is ~1ms.

set -uo pipefail

cfg="${KUBECONFIG:-$HOME/.kube/config}"
# KUBECONFIG may be a colon-separated list; the first entry wins for reads.
cfg="${cfg%%:*}"
[[ -r "$cfg" ]] || exit 0

ctx=$(awk '/^current-context:/ { print $2; exit }' "$cfg" | tr -d '"')
[[ -n "$ctx" ]] || exit 0

case "$ctx" in
  *prod*) printf '#[fg=red,bold]%s#[default]' "$ctx" ;;
  *stag*) printf '#[fg=yellow]%s#[default]'   "$ctx" ;;
  *)      printf '#[fg=cyan]%s#[default]'     "$ctx" ;;
esac
