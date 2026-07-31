# ─── zsh entrypoint ─────────────────────────────────────────────────────
# Real config lives in conf.d/, sourced in filename order. Restructured from a
# single 490-line ~/.zshrc on 2026-07-31 so it lives in the tracked
# ~/.config repo and syncs across machines.
#
#   00-options     shell options, history, PATH, $EDITOR
#   10-prompt      PS1 (unchanged from the original)
#   20-completion  compinit + zstyles
#   30-tools       fzf, zoxide, direnv, atuin, nvm, zsh plugins  (order matters)
#   40-git         aliases + fzf branch pickers
#   50-kube        aliases + fzf pod pickers, stern helpers
#   60-aibound     port-forwards, db tunnels, service helpers
#   70-misc        navigation, editors, klogz, yazi
#
# Add a file, it loads. No edits needed here.

ZSH_CONFIG_DIR="${ZDOTDIR:-$HOME/.config/zsh}"

for _zrc in "$ZSH_CONFIG_DIR"/conf.d/*.zsh; do
  [ -r "$_zrc" ] && source "$_zrc"
done
unset _zrc

# ─── PATH hygiene ───────────────────────────────────────────────────────
# Done here, after every conf.d file has run, because some of them source
# third-party snippets that prepend to PATH as a raw string rather than via the
# `path` array — ~/.config/envman/PATH.env does
#   export PATH="$HOME/.local/bin:$PATH"
# which re-adds an entry 00-options.zsh already placed. Deduping at the end
# catches all of them regardless of load order. -U keeps the first occurrence,
# so precedence is preserved; (N-/) drops entries that aren't real directories.
typeset -gU path PATH
path=( ${^path}(N-/) )

# ─── credentials ────────────────────────────────────────────────────────
# Gitignored, chmod 600. Guarded so a fresh machine without it starts clean.
[ -f "$ZSH_CONFIG_DIR/.zshrc.secrets" ] && source "$ZSH_CONFIG_DIR/.zshrc.secrets"

# ─── machine-local overrides ────────────────────────────────────────────
# Also gitignored — for anything that should not follow you to another machine.
[ -f "$ZSH_CONFIG_DIR/.zshrc.local" ] && source "$ZSH_CONFIG_DIR/.zshrc.local"

# Never let a failed [ -f ] test above become the shell's exit status, which
# would break callers doing `zsh -i -c '...' && something`.
true
