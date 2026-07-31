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

# ─── bat ────────────────────────────────────────────────────────────────
# Used for the ^T fzf preview (see 30-tools.zsh) and nothing else. `cat` is
# deliberately left alone — aliasing a core command was a behaviour change that
# was never asked for.
export BAT_THEME="Catppuccin Mocha"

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
