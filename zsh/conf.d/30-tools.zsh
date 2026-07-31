# ─── third-party tool integration ───────────────────────────────────────
# Load order in this file is deliberate. See the notes at each section.

# ─── fzf ────────────────────────────────────────────────────────────────
# Old ~/.zshrc:3 was `[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh` — that file has
# never existed on this machine, so ^T / ^R / M-c were silently unbound the
# whole time. `fzf --zsh` (fzf >= 0.48) is the supported path now.
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_DEFAULT_OPTS='
  --height=60% --layout=reverse --border=rounded --info=inline
  --bind=ctrl-u:preview-half-page-up,ctrl-d:preview-half-page-down
  --bind=ctrl-/:toggle-preview
  --color=fg+:bold,bg+:-1,hl:magenta,hl+:magenta:bold,info:cyan,prompt:magenta
  --color=pointer:magenta,marker:green,border:#585b70'

# ^T — insert a file path, with a syntax-highlighted preview.
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range=:200 {}'"

# M-c — cd into a directory, previewing its contents.
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'ls -A --color=always {} 2>/dev/null || ls -A {}'"

if command -v fzf >/dev/null; then
  # fzf's init preamble runs `builtin emulate zsh` twice to protect itself from
  # exotic option settings. That cannot reset the `zle` option when the shell
  # has no terminal (`zsh -i -c ...`), so it prints "can't change option: zle"
  # twice. Harmless, and silent in a real terminal — but scripts that source
  # this shouldn't see it. Loading is NOT skipped, so the ^T/^R/M-c bindings
  # are always installed.
  if [[ -t 0 ]]; then
    source <(fzf --zsh)
  else
    source <(fzf --zsh) 2>/dev/null
  fi
fi

# ─── zoxide ─────────────────────────────────────────────────────────────
# Hooks chpwd, so plain `cd` keeps feeding the ranking database. Deliberately
# no extra aliases: `z <fragment>` and `zi` are the interface.
eval "$(zoxide init zsh)"

# ─── direnv ─────────────────────────────────────────────────────────────
# Per-repo env on cd (.envrc): discovery's .env, GOFLAGS, .venv activation.
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# ─── atuin ──────────────────────────────────────────────────────────────
# Takes ^R only. --disable-up-arrow leaves Up/Down to
# zsh-history-substring-search, bound further down, which is the behaviour
# carried over from ~/.zshrc:140-141.
if command -v atuin >/dev/null; then
  eval "$(atuin init zsh --disable-up-arrow)"
  # atuin also binds '?' to its natural-language AI mode, which fires when the
  # line is empty. That needs an atuin account and silently reinterprets a very
  # ordinary key, so '?' goes back to inserting a question mark. (Mid-line '?'
  # already self-inserted; this only changes the empty-buffer case.)
  bindkey '?' self-insert
fi

# ─── nvm (lazy) ─────────────────────────────────────────────────────────
# Sourcing nvm.sh eagerly costs ~600ms. These stubs replace themselves on
# first use. Carried over from ~/.zshrc:116-130.
export NVM_DIR="$HOME/.nvm"
load_nvm() {
  unset -f nvm node npm npx
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
}
nvm() { load_nvm; nvm "$@"; }
node() { load_nvm; node "$@"; }
npm() { load_nvm; npm "$@"; }
npx() { load_nvm; npx "$@"; }

# ─── zsh plugins ────────────────────────────────────────────────────────
# Order is load-bearing:
#   1. autosuggestions
#   2. history-substring-search, then its keybindings
#   3. syntax-highlighting MUST be last — it wraps the ZLE widgets the other
#      two install, and loading it earlier leaves them unhighlighted.
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-history-substring-search/zsh-history-substring-search.zsh

# Re-assert Up/Down after atuin and fzf have had their turn at the keymap.
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down

source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ─── envman ─────────────────────────────────────────────────────────────
# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"
