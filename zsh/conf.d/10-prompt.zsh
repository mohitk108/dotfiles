# ─── prompt ─────────────────────────────────────────────────────────────
# Copied verbatim from ~/.zshrc:1-2. Deliberately unchanged.
# Cluster/branch context lives in the tmux status bar instead, so this stays
# exactly as it was.

autoload -U colors && colors
PS1="%{$fg[magenta]%}%~%{$fg[red]%} %{$reset_color%}$%b "
