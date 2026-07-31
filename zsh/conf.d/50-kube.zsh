# ─── kubernetes ─────────────────────────────────────────────────────────
# ~490 invocations across 5 clusters. Carried over from ~/.zshrc:84, 89, 102-104

# ─── existing aliases, unchanged ────────────────────────────────────────
alias kc=kubectl
alias kcl='kubectl logs -f'
alias kgp='kubectl get pods'
alias kj='kubectl get jobs'
alias pfwd="kubectl port-forward -n postgres service/postgres 5444:5432"
alias fluxsync="flux reconcile source git flux-system --namespace=flux-system && flux reconcile kustomization flux-system --namespace=flux-system"

# ─── context / namespace ────────────────────────────────────────────────
# kubectx and kubens (Go build, v0.11.0) already open an fzf picker when
# called with no arguments — no wrapper needed. `kubectx -` toggles back to
# the previous context. Readable short names come from the one-time aliases
# in ~/.config/zsh/kubectx-aliases.sh.
alias kx='kubectx'
alias kn='kubens'

# Current namespace, or "default" if none is set on the context.
_k_ns() {
  local ns
  ns=$(kubectl config view --minify -o jsonpath='{..namespace}' 2>/dev/null)
  print -r -- "${ns:-default}"
}

# ─── shared fzf pod picker ──────────────────────────────────────────────
# The reason this file exists. History shows 40-char
# siem-jamf-<uuid>-<hash> pod names retyped 3-6 times each; nothing below
# requires typing one.
#
# Prints the selected pod name(s), one per line. $1 = namespace,
# $2 = extra fzf flags (e.g. --multi), $3 = resource (default pods).
_k_pick() {
  local ns="${1:-$(_k_ns)}" extra="${2:-}" res="${3:-pods}"
  kubectl get "$res" -n "$ns" --sort-by=.metadata.creationTimestamp 2>/dev/null \
    | fzf --header-lines=1 --tac ${extra:+$extra} \
          --prompt="$res ($ns) > " \
          --preview "kubectl logs --tail=200 -n $ns {1} 2>&1 || kubectl describe ${res%s} -n $ns {1}" \
          --preview-window=right:60%:wrap \
    | awk '{print $1}'
}

# ─── kl: tail by pattern, all matching pods at once ─────────────────────
# `kl siem-jamf` tails every jamf sync pod together — the whole reason
# stern was installed. Accepts any extra stern flags.
kl() {
  if [[ -z "$1" ]]; then
    print -ru2 -- "usage: kl <pod-regex> [stern flags]   (e.g. kl siem-jamf)"
    print -ru2 -- "       namespace defaults to the current one ($(_k_ns))"
    return 2
  fi
  local pattern="$1"; shift
  stern -n "$(_k_ns)" "$pattern" "$@"
}

# ─── klp: pick pods, then tail them through klogz so it lands in ~/logs ──
klp() {
  local ns="${1:-$(_k_ns)}" pods
  pods=$(_k_pick "$ns" --multi)
  [[ -z "$pods" ]] && return 0

  # stern matches on a regex, so several picked pods become one alternation.
  local pattern
  pattern=$(print -r -- "$pods" | paste -sd'|' -)
  local label
  label=$(print -r -- "$pods" | head -1 | cut -d'-' -f1-2)

  print -r -- "Tailing: $pattern"
  klogz follow "$label" stern -n "$ns" "$pattern"
}

# ─── kex: pick a pod, exec into it ──────────────────────────────────────
kex() {
  local ns="${1:-$(_k_ns)}" pod
  pod=$(_k_pick "$ns")
  [[ -z "$pod" ]] && return 0
  print -r -- "exec → $pod"
  # Distroless/alpine images often lack bash; fall back to sh.
  kubectl exec -it -n "$ns" "$pod" -- bash 2>/dev/null \
    || kubectl exec -it -n "$ns" "$pod" -- sh
}

# ─── kdesc: pick a pod, describe it ─────────────────────────────────────
kdesc() {
  local ns="${1:-$(_k_ns)}" pod
  pod=$(_k_pick "$ns")
  [[ -z "$pod" ]] && return 0
  kubectl describe pod -n "$ns" "$pod"
}

# ─── kjd: multi-select job delete ───────────────────────────────────────
# Replaces 25 hand-typed `kc delete job <long-name>` calls.
kjd() {
  local ns="${1:-$(_k_ns)}" jobs
  jobs=$(_k_pick "$ns" --multi jobs)
  [[ -z "$jobs" ]] && return 0

  print -r -- "About to delete job(s) in $ns:"
  print -r -- "$jobs" | sed 's/^/  /'
  local confirm
  read "confirm?Delete? [y/N] "
  [[ "$confirm" =~ ^[Yy]$ ]] || { print -r -- "Aborted."; return 1 }

  print -r -- "$jobs" | xargs -r kubectl delete job -n "$ns"
}

# ─── kpf: pick a service, port-forward it ───────────────────────────────
# For one-off forwards; the fixed AIBound set lives in 60-aibound.zsh.
kpf() {
  local ns="${1:-$(_k_ns)}" svc port
  svc=$(kubectl get svc -n "$ns" 2>/dev/null \
    | fzf --header-lines=1 --prompt="svc ($ns) > " | awk '{print $1}')
  [[ -z "$svc" ]] && return 0
  read "port?local port: "
  [[ -z "$port" ]] && return 0
  kubectl port-forward -n "$ns" "svc/$svc" "$port:80"
}
