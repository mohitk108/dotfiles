# ─── completion ─────────────────────────────────────────────────────────
# Moved from ~/.zshrc:49, 142-147, 152-153

# Include dotfiles in completion results.
_comp_options+=(globdots)

# Docker Desktop completions.
fpath=(/Users/gynnko/.docker/completions $fpath)

autoload -Uz compinit
# -d caches to ~/.zcompdump; this is what keeps startup at ~0.1s.
compinit -d ~/.zcompdump

# ─── completion behaviour ───────────────────────────────────────────────
zstyle ':completion:*' menu select                       # arrow-key menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' # case-insensitive
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{cyan}%d%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zsh/cache"
# Don't offer the argument already on the line a second time.
zstyle ':completion:*:(rm|kill|diff):*' ignore-line other

# ─── OpenClaw completion ────────────────────────────────────────────────
[ -f "$HOME/.openclaw/completions/openclaw.zsh" ] && \
  source "$HOME/.openclaw/completions/openclaw.zsh"
