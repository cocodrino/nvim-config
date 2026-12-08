> A batteries-included Neovim configuration built on top of [NvChad](https://github.com/NvChad/NvChad).

# Neovim Config

This is an opinionated Neovim setup that extends NvChad with extra plugins for navigation, LSP, Git, terminal management, and UI enhancements.

## What gets backed up?

Only `~/.config/nvim` needs to be version-controlled. With `lazy.nvim`, plugins are downloaded automatically on the first launch into `~/.local/share/nvim/lazy/`. The included `lazy-lock.json` pins the exact versions of every plugin, so the setup is reproducible.

You do **not** need to back up `~/.local/share/nvim` unless you want to avoid re-downloading plugins.

## Requirements

- Neovim **0.11+** (this config is used on 0.12)
- `git`
- A [Nerd Font](https://www.nerdfonts.com/) for icons
- A C compiler for `nvim-treesitter` (macOS already ships `clang`; on Linux install `gcc` / `build-essential`)
- `rustup` for Rust editing

Plugins, colors, and keymaps live in this repo. Binaries do not: Neovim only looks them up on `PATH`.

## Installation / Restore

1. Back up your current Neovim config (if any):

   ```bash
   mv ~/.config/nvim ~/.config/nvim.bak
   ```

2. Clone this repository into `~/.config/nvim`:

   ```bash
   git clone https://github.com/cocodrino/nvim-config.git ~/.config/nvim
   ```

3. Install the tools this config calls. Versions are whatever is current on the machine; they are not pinned in git.

   macOS (Homebrew):

   ```bash
   brew install neovim rustup biome ktlint kotlin-lsp pyright typescript-language-server vscode-langservers-extracted
   rustup default stable
   rustup component add rustfmt rust-analyzer
   ```

   Arch Linux (`paru` installs both official packages and AUR):

   ```bash
   paru -S neovim rustup biome ktlint pyright typescript-language-server vscode-html-languageserver vscode-css-languageserver
   rustup default stable
   rustup component add rustfmt rust-analyzer
   ```

   Kotlin is the one package that does not match across systems. This config runs the JetBrains binary `kotlin-lsp` (`brew install kotlin-lsp`). Arch's `kotlin-language-server` is a different server and a different command, so it will not attach. On Linux, install JetBrains `kotlin-lsp` from <https://github.com/Kotlin/kotlin-lsp> and make sure `kotlin-lsp` is on `PATH`.

   `stylua` (Lua) and `prettier` (JS/TS fallback) are configured but were not installed on the original machine. `biome` is what formats JS/TS there. `lua-language-server` is what NvChad enables for Lua and was also not installed. On Arch those three are `paru -S stylua prettier lua-language-server`. On macOS, `brew install stylua prettier lua-language-server`.

4. Start Neovim:

   ```bash
   nvim
   ```

   `lazy.nvim` installs NvChad and every plugin at the commits in `lazy-lock.json`. Wait until it finishes, then restart Neovim. Treesitter parsers listed in `lua/plugins/init.lua` and `lua/plugins/treesitter.lua` download on that first run (`auto_install` is on).

## What a second machine will match

| In this repo | Restored how |
|---|---|
| `lua/`, `init.lua`, `lazy-lock.json` | clone |
| Plugin source trees | first `nvim` launch, pinned by `lazy-lock.json` |
| Treesitter parsers | downloaded by nvim-treesitter |
| `rust-analyzer`, `rustfmt`, `pyright`, `typescript-language-server`, `vscode-html-language-server`, `vscode-css-language-server`, `kotlin-lsp`, `biome`, `ktlint` | install commands above |

Not in the repo, and not required to edit: `~/.local/share/nvim` (plugin checkouts and parsers). Deleting it only forces a re-download.

## Included plugins

- **LSP**: `nvim-lspconfig` with `rust_analyzer`, `pyright`, `ts_ls`, `kotlin_lsp`, `html`, `cssls`
- **Fuzzy finder**: `telescope.nvim` + `project.nvim` extension
- **Git**: `gitsigns.nvim`, `codediff.nvim`, `git-worktree.nvim`
- **Navigation**: `flash.nvim`, `harpoon`
- **Editing**: `mini.nvim` (`surround` on `gs`, `animate`, `cursorword`, `indentscope`, `map`)
- **UI/UX**: `noice.nvim`, `nvim-notify`
- **File tree**: `nvim-tree.lua`
- **Terminal**: `nvchad.term` with custom keymaps

## Keymap groups

`<leader>` is `<Space>`.

| Group | Prefix | Description |
|-------|--------|-------------|
| Telescope | `<leader>f` | Find files, keymaps, commands, registers, git pickers, projects |
| Git | `<leader>g` | Git pickers and commands |
| CodeDiff | `<leader>gD` | Git diff explorer |
| Console | `<leader>hc` | Terminal management |
| Harpoon | `<leader>hp` | Pin and jump between files |
| LSP | `<leader>l` | Go to definition, references, rename, code actions, diagnostics |
| Tree | `<leader>t` | File tree |
| Workspace | `<leader>w` | Git worktrees |

Check `lua/mappings.lua` and the files under `lua/plugins/` for the full keymap list.

## Customization

All custom configuration lives in `lua/`. Edit the files you want, restart Neovim, and the changes will take effect.

If you fork this repository, commit your changes there and keep your own backup.

## License

This repository retains the license of the original NvChad starter.
