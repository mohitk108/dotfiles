# ─── misc: navigation, editors, klogz, one-offs ─────────────────────────
# Moved from ~/.zshrc:4-16, 75-83, 86, 88, 90-94, 312-321

# ─── editors ────────────────────────────────────────────────────────────
alias vi=nvim
alias vim=nvim
alias im=nvim
# .zshrc now lives in the tracked ~/.config/zsh tree.
alias src="source ${ZDOTDIR:-$HOME}/.zshrc"

# ─── navigation ─────────────────────────────────────────────────────────
alias wr="cd ~/Work/aibound/"
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias c='clear'
alias h='history'
alias py=python3

# Open the current directory in Finder. ^F is bound to this — do not reuse
# that key elsewhere.
finder() {
  open .
}
zle -N finder
bindkey '^f' finder

mkcd() {
  mkdir -p "$1" && cd "$1"
}

# ─── yazi: file manager that leaves you in the directory you browsed to ──
y() {
  local tmp cwd
  tmp="$(mktemp -t yazi-cwd.XXXXXX)"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# ─── bat ────────────────────────────────────────────────────────────────
alias cat='bat --paging=never'
alias catp='command cat'          # the real cat, for piping into things
export BAT_THEME="Catppuccin Mocha"
# `bat` falls back to its default theme if that one isn't installed.

# ─── one-offs ───────────────────────────────────────────────────────────
alias cmake="cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
alias venv="source .venv/bin/activate"
alias dl-audio="yt-dlp -x --audio-format=\"mp3\""

normalize() {
  ffmpeg -i "$1" -af loudnorm=I=-14:TP=-1.0:LRA=11 -c:v copy -c:a aac -b:a 192k output.mp4
}

# ─── klogz (your own tool — ~/Work/klogz) ───────────────────────────────
export KLOGZ_DIR="$HOME/logs"
alias lcap='klogz cap'
alias lf='klogz follow'
alias ll='klogz look'
alias lst='klogz last'
alias lg='klogz grep'
alias lc='klogz clean'
alias klf='klogz klf'

# ─── tmux sessionizer on ^O ─────────────────────────────────────────────
# ^F is taken by `finder` above, so the sessionizer gets ^O.
_sessionizer_widget() {
  ~/.config/tmux/scripts/sessionizer.sh < /dev/tty > /dev/tty 2>&1
  zle reset-prompt
}
zle -N _sessionizer_widget
bindkey '^o' _sessionizer_widget
