# ─── shell options, history, environment ─────────────────────────────────
# Moved from ~/.zshrc:49-73, 132-138, 149-157

# ─── PATH ───────────────────────────────────────────────────────────────
path=(
  /opt/homebrew/share/google-cloud-sdk/bin
  /opt/homebrew/opt/libpq/bin
  "$HOME/.local/bin"
  "$HOME/go/bin"
  "$HOME/.lmstudio/bin"
  $path
)
# Drop duplicate and nonexistent PATH entries (-U unique, -N existing only).
typeset -gU path
path=($^path(N))

# ─── editor ─────────────────────────────────────────────────────────────
export EDITOR="nvim"
export VISUAL="nvim"
export MANPAGER="nvim +Man!"
export MAILSYNC_MUTE=1

# ─── history ────────────────────────────────────────────────────────────
# Raised from 10000; atuin (30-tools.zsh) indexes this and gets more useful
# the deeper it goes.
HISTFILE=$HOME/.zsh_history
HISTSIZE=200000
SAVEHIST=200000
export HISTIGNORE='exit:cd:ls:bg:fg:history:f:fd:vim'

setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY
setopt EXTENDED_HISTORY
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt CORRECT

# ─── edit the current command line in $EDITOR with ^Xe ──────────────────
autoload -Uz edit-command-line
zmodload zsh/complist
zle -N edit-command-line
bindkey '^Xe' edit-command-line
