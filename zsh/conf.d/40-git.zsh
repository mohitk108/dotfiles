# ─── git ────────────────────────────────────────────────────────────────
# Your top command by a wide margin (950 invocations in ~/.zsh_history).
# Carried over from ~/.zshrc:95-99, 105, 322

# ─── existing aliases, unchanged ────────────────────────────────────────
alias g='git'
alias gs='git status'
alias gl='git log --oneline --graph --decorate'
alias gf='git fetch && git pull'
alias gb='git branch'

# ─── added ──────────────────────────────────────────────────────────────
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gco='git checkout'
alias gp='git push'
alias gpf='git push --force-with-lease'   # never bare --force
alias gd='git diff'
alias gds='git diff --staged'
alias ga='git add'
alias gaa='git add -A'
alias gst='git stash'
alias gsp='git stash pop'
alias grb='git rebase'
alias gcp='git cherry-pick'
alias gwt='git worktree'
alias glg='git log --graph --pretty=format:"%C(auto)%h%d %s %C(black)%C(bold)%cr %an"'

# glab pipeline trigger on the current branch (from ~/.zshrc:322)
alias pipeline='glab pipeline run -b "$(git branch --show-current)" --variables FORCE_PUSH:true'

# ─── gsw: switch branch, fzf-picked when given no argument ──────────────
# History shows 140 checkout/switch calls. With an argument this is just
# `git switch`; bare, it lists branches newest-first with a log preview.
gsw() {
  if [[ -n "$1" ]]; then
    git switch "$@"
    return
  fi
  local branch
  branch=$(
    git for-each-ref --sort=-committerdate refs/heads refs/remotes \
      --format='%(refname:short)|%(committerdate:relative)|%(authorname)' \
    | grep -v '^origin/HEAD' \
    | awk -F'|' '{printf "%-45s %-18s %s\n", $1, $2, $3}' \
    | fzf --prompt='switch > ' \
          --preview 'git log --oneline --graph --decorate --color=always -20 {1}' \
          --preview-window=right:55% \
    | awk '{print $1}'
  )
  [[ -z "$branch" ]] && return 0
  # A remote branch needs the origin/ prefix stripped to create a local one.
  if [[ "$branch" == origin/* ]]; then
    git switch "${branch#origin/}" 2>/dev/null || git switch --track "$branch"
  else
    git switch "$branch"
  fi
}

# ─── gbd: multi-select branch delete ────────────────────────────────────
# Replaces the old `gda` (~/.zshrc:105), which was
#   git branch | grep -v main | xargs -I {} git branch -D {}
# — an unconditional force-delete of every non-main branch, no confirmation,
# no unmerged check. This asks, and defaults to a safe -d.
gbd() {
  local branches
  branches=$(
    git for-each-ref --sort=-committerdate refs/heads \
      --format='%(refname:short)|%(committerdate:relative)' \
    | awk -F'|' '{printf "%-45s %s\n", $1, $2}' \
    | fzf --multi --prompt='delete branch(es) > ' \
          --header='TAB to mark multiple, ENTER to confirm' \
          --preview 'git log --oneline --graph --color=always -20 {1}' \
          --preview-window=right:55% \
    | awk '{print $1}'
  )
  [[ -z "$branches" ]] && return 0

  print -r -- "About to delete:"
  print -r -- "$branches" | sed 's/^/  /'
  local confirm
  read "confirm?Delete these? [y/N] "
  [[ "$confirm" =~ ^[Yy]$ ]] || { print -r -- "Aborted."; return 1 }

  # -d refuses to drop unmerged work. Report those instead of forcing.
  local b failed=()
  while IFS= read -r b; do
    [[ -z "$b" ]] && continue
    git branch -d "$b" 2>/dev/null || failed+=("$b")
  done <<< "$branches"

  if (( ${#failed} )); then
    print -r -- ""
    print -r -- "Not deleted — unmerged commits would be lost:"
    printf '  %s\n' "${failed[@]}"
    print -r -- "Force with: git branch -D ${failed[*]}"
    return 1
  fi
}

# ─── lazygit on ^G ──────────────────────────────────────────────────────
alias lzg='lazygit'
_lazygit_widget() {
  # Redraw the prompt cleanly after lazygit's full-screen UI exits.
  lazygit < /dev/tty > /dev/tty 2>&1
  zle reset-prompt
}
zle -N _lazygit_widget
bindkey '^g' _lazygit_widget
