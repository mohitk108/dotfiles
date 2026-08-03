# Neovim config

An [AstroNvim](https://github.com/AstroNvim/AstroNvim) v5 configuration, tracked as
part of the `~/.config` dotfiles repo. There is nothing to clone or install
separately — the repo already puts this at `~/.config/nvim`; `nvim` bootstraps
`lazy.nvim` on first launch and installs everything pinned in `lazy-lock.json`.

## Layout

`init.lua` bootstraps `lazy.nvim` and nothing else. It calls `lazy_setup.lua` (the
AstroNvim spec and lazy options), which imports `lua/plugins/`, and finally
`polish.lua`, which runs last and holds plain `vim.opt` settings that don't belong
to any plugin.

| File | Contents |
| ---- | -------- |
| `lua/lazy_setup.lua` | AstroNvim v5 spec, leader keys, disabled rtp plugins |
| `lua/polish.lua` | Loose options: soft wrap, system clipboard, no swapfile, `tabstop`, rounded window borders |
| `lua/plugins/astroui.lua` | Colorscheme choice and LSP-loading icons |
| `lua/plugins/astrolsp.lua` | Format-on-save, codelens, LSP mappings and handlers |
| `lua/plugins/vague.lua` | The active theme, with a hand-tuned palette |
| `lua/plugins/treesitter.lua` | Parsers (`lua`, `vim`) and treesitter folding |
| `lua/plugins/copilot-chat.lua` | CopilotChat in a float; `<Leader>cc` / `ce` / `cf` |
| `lua/plugins/dadbod.lua` | SQL UI; `<Leader>D` toggles, reads `$POC_DB` |

The colorscheme is declared only in `astroui.lua`. `vague.lua` configures the theme
but must not apply it, or the two disagree about which theme wins.

Everything else is AstroNvim defaults. There is deliberately no `astrocore.lua`,
`mason.lua`, or `none-ls.lua` override — those were template placeholders fenced off
by `if true then return {} end`, so they never ran, and the defaults they would have
restated already work. Mason installs language servers through AstroNvim's own
integration, so `:Mason` is populated without a `mason-tool-installer` spec. Adding
astrocommunity back is two lines: a `lua/community.lua` returning the packs, and
`{ import = "community" }` in `lazy_setup.lua`.

## Lua tooling

`.stylua.toml` (formatting), `selene.toml` with `neovim.yml` (linting against the
neovim standard library), and `.luarc.json` / `.neoconf.json` (lua_ls, with its own
formatter turned off in favour of stylua). `stylua`, `selene`, and
`lua-language-server` are installed through Mason.

## Conventions

Leader is `<Space>`, local leader is `,`. Plugin versions are pinned in
`lazy-lock.json` — commit it after `:Lazy update` or `:Lazy clean` so both machines
resolve to the same tree.
