# Neovim Config Tutorial

This config turns Neovim into a VSCode-like IDE — keyboard-only, TUI, no mouse
required. It maps VSCode's panels onto Neovim plugins:

| VSCode panel        | This config                          |
|----------------------|---------------------------------------|
| Explorer              | neo-tree (sidebar) + Oil (buffer-style) |
| Search                | Telescope (fuzzy finder)              |
| Source Control        | Gitsigns + Neogit + Diffview + lazygit |
| Run and Debug          | nvim-dap + dap-ui                     |
| Testing                | neotest                               |
| Extensions / Copilot Chat | Claude Code (claudecode.nvim)      |
| Problems                | Trouble + diagnostics                |
| Terminal                | toggleterm                            |
| Breadcrumbs              | nvim-navic (in the winbar)          |
| Command Palette          | Telescope commands / keymaps / `:`  |

**Leader key is `Space`.** Every leader sequence below starts with a tap of
`Space`, then the listed keys. Press `Space` and wait — [which-key](https://github.com/folke/which-key.nvim)
pops up a menu of everything available from there, so you rarely need to
memorize this document; treat it as a reference, not a script.

---

## Table of contents

1. [Explorer (file tree)](#1-explorer-file-tree)
2. [Fuzzy finder / command palette (Telescope)](#2-fuzzy-finder--command-palette-telescope)
3. [Buffers & tabs](#3-buffers--tabs)
4. [Windows & splits](#4-windows--splits)
5. [Editing](#5-editing)
6. [LSP (go-to, hover, rename, code actions)](#6-lsp-go-to-hover-rename-code-actions)
7. [Completion](#7-completion)
8. [Diagnostics & Problems panel](#8-diagnostics--problems-panel)
9. [Git](#9-git)
10. [AI chat (Claude Code)](#10-ai-chat-claude-code)
11. [Debugger (Run and Debug)](#11-debugger-run-and-debug)
12. [Testing](#12-testing)
13. [Terminal](#13-terminal)
14. [Breadcrumbs](#14-breadcrumbs)
15. [UI toggles & dashboard](#15-ui-toggles--dashboard)
16. [Folding, quickfix, undo](#16-folding-quickfix-undo)
17. [Plugin management](#17-plugin-management)
18. [External dependencies](#18-external-dependencies)

---

## 1. Explorer (file tree)

Two file explorers, for two different jobs — like VSCode's Explorer sidebar
plus the ability to edit a directory listing as text.

**neo-tree** — persistent sidebar tree, the VSCode Explorer equivalent.

| Key | Action |
|---|---|
| `<leader>e` | Toggle Explorer sidebar |
| `<C-b>` | Toggle Explorer sidebar (VSCode's mnemonic — replaces Vim's default page-up; use `<C-u>` for that) |
| `<leader>fE` | Reveal current file in Explorer |

Inside the neo-tree window:

| Key | Action |
|---|---|
| `<CR>` | Open file / expand dir |
| `<space>` | Toggle expand/collapse |
| `<C-v>` / `<C-x>` / `<C-t>` | Open in vsplit / split / new tab |
| `a` | Add file/dir |
| `d` | Delete |
| `r` | Rename |
| `c` / `m` | Copy / move |
| `R` | Refresh |
| `H` | Toggle hidden files |
| `/` | Fuzzy-find in tree |
| `q` | Close |

**Oil** — edit a directory listing as a normal buffer (delete a line = delete
the file, save = apply changes). Good for quick bulk renames.

| Key | Action |
|---|---|
| `-` | Open Oil at the current file's parent directory |
| `<leader>E` | Open Oil in a floating window |
| `<CR>` | Open / enter directory |
| `C-v` / `C-x` / `C-t` | Open in vsplit / split / new tab |
| `C-p` | Preview |
| `-` (inside Oil) | Go to parent dir |
| `g.` | Toggle hidden files |
| `gx` | Open externally (xdg-open) |
| `g?` | Help |

---

## 2. Fuzzy finder / command palette (Telescope)

This is the closest thing to VSCode's `Ctrl+Shift+P` / `Ctrl+P` — one plugin,
many pickers, all under `<leader>f`, `<leader>g`, `<leader>s`.

| Key | Action |
|---|---|
| `<leader>ff` | Find files |
| `<leader>fr` | Recent files |
| `<leader>fb` | Find open buffers |
| `<leader>fn` | Find file in this Neovim config |
| `<leader>fg` | Live grep (project-wide text search) |
| `<leader>fw` | Grep word under cursor |
| `<leader>f/` | Fuzzy search in current buffer |
| `<leader>fs` | Document symbols (functions/classes in this file) |
| `<leader>fS` | Workspace symbols |
| `<leader>fd` | Diagnostics list |
| `<leader>fh` | Help tags |
| `<leader>fk` | Keymaps (search *this* cheat sheet, live, from inside Neovim) |
| `<leader>fc` | Colorschemes |
| `<leader>fo` | Vim options |
| `<leader>fC` | Commands |
| `<leader>f:` | Command history |
| `<leader>fm` | Marks |
| `<leader>f"` | Registers |
| `<leader>ft` | Find TODO/FIXME comments |

Inside any Telescope picker:

| Key | Action |
|---|---|
| `<CR>` | Open selection |
| `<C-x>` / `<C-v>` / `<C-t>` | Open in split / vsplit / tab |
| `<C-j>` / `<C-k>` (insert) or `j`/`k` (normal) | Move selection |
| `<Tab>` | Multi-select |
| `<C-q>` | Send all results to quickfix |
| `<C-u>` / `<C-d>` | Scroll preview |
| `<Esc>` or `q` | Close |

---

## 3. Buffers & tabs

`bufferline.nvim` gives you a VSCode-style tab bar across the top.

| Key | Action |
|---|---|
| `<S-h>` / `<S-l>` | Previous / next buffer |
| `[b` / `]b` | Previous / next buffer (bufferline cycle) |
| `<leader>bp` | Pick a buffer visually |
| `<leader>bP` | Pick a buffer to close |
| `<leader>bl` / `<leader>bh` | Close all buffers to the right / left |
| `<leader>bd` | Delete (close) buffer |
| `<leader>bD` | Force-delete buffer |
| `<leader>bo` | Close all *other* buffers |
| `<leader>ub` | Toggle the bufferline itself |

Real Vim tabs (rarely needed — buffers usually suffice) live under `<leader><tab>`:

| Key | Action |
|---|---|
| `<leader><tab>n` | New tab |
| `<leader><tab>d` | Close tab |
| `<leader><tab>[` / `<leader><tab>]` | Prev / next tab |

---

## 4. Windows & splits

| Key | Action |
|---|---|
| `<C-h>/<C-j>/<C-k>/<C-l>` | Move focus between splits |
| `<C-Up>/<C-Down>` | Resize split height |
| `<C-Left>/<C-Right>` | Resize split width |
| `<leader>-` | Split horizontally |
| `<leader>\|` | Split vertically |
| `<leader>wd` | Close window |

---

## 5. Editing

Core Vim motions still apply — these are the extras layered on top.

| Key | Action |
|---|---|
| `s` | Flash jump — type 2 chars, jump anywhere on screen |
| `S` | Flash treesitter jump (jump to syntax nodes) |
| `gcc` / `gbc` | Toggle line / block comment |
| `gc` / `gb` (operator) | Comment a motion, e.g. `gcap` comments a paragraph |
| `ys{motion}{char}` | Add surround, e.g. `ysiw"` surrounds word in quotes |
| `ds{char}` | Delete surround, e.g. `ds"` |
| `cs{old}{new}` | Change surround, e.g. `cs"'` |
| `S{char}` (visual mode) | Surround selection |
| `<C-space>` | Expand treesitter selection (repeatable) |
| `<BS>` (after expand) | Shrink selection |
| `af`/`if`, `ac`/`ic`, `aa`/`ia`, `ab`/`ib` | Around/inner function, class, parameter, block (text objects) |
| `]f`/`[f`, `]c`/`[c` | Jump to next/prev function, class |
| `<leader>cs` / `<leader>cS` | Swap parameter with next / previous |
| `<A-j>`/`<A-k>` | Move line(s) down/up (normal, insert, visual) |
| `<`/`>` (visual) | Indent, keeping selection |
| `p` (visual) | Paste without overwriting your register |
| `Y` | Yank to end of line |
| `<M-e>` | Fast-wrap (autopairs — wrap the next text object in a bracket) |
| `<leader>u` | Toggle undo tree |

Auto-behaviors you don't need a key for: bracket/quote auto-pairing, HTML/JSX
tag auto-closing, format-on-save, and `jk`-style escape sequences (better-escape).

---

## 6. LSP (go-to, hover, rename, code actions)

Standard Vim `g`-prefixed navigation, plus a `<leader>c` (code) group —
this is VSCode's F12/hover/rename/quick-fix bundle.

| Key | Action |
|---|---|
| `K` | Hover docs |
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gi` | Go to implementation |
| `gr` | Find references |
| `gy` | Go to type definition |
| `gK` | Signature help |
| `<leader>cr` | Rename symbol |
| `<leader>ca` | Code action |
| `<leader>cA` | Source action (organize imports, etc.) |
| `<leader>cl` | Run codelens |
| `<leader>cL` | Refresh codelens |
| `<leader>ch` | Toggle inlay hints |
| `<leader>cf` | Format buffer |
| `<leader>li` | Run linter manually |
| `]d`/`[d` | Next/prev diagnostic |
| `]e`/`[e` | Next/prev error specifically |

LSP servers auto-install via Mason for Lua, TS/JS, Python, Rust, C/C++, Bash,
JSON, HTML, CSS, Tailwind, and Markdown. Formatting runs on save (stylua,
prettier, black+isort, rustfmt, clang-format, shfmt); linting runs on save/insert-leave
(eslint_d, luacheck, pylint, shellcheck).

---

## 7. Completion

`blink.cmp` powers the autocomplete popup — this is always-on, no keybind needed
to trigger it.

| Key | Action |
|---|---|
| `<Tab>` / `<S-Tab>` | Next/prev snippet placeholder (or fallback) |
| `<C-n>` / `<C-p>` | Next/prev completion item |
| `<C-y>` | Accept selected completion |
| `<C-space>` | Show completion / toggle docs |
| `<C-e>` | Dismiss completion |
| `<C-b>` / `<C-f>` (insert mode only) | Scroll docs popup up/down |

Note: `<C-b>` only does docs-scroll in *insert* mode; in normal mode it's
bound to the Explorer toggle (see §1) — no conflict, different mode.

---

## 8. Diagnostics & Problems panel

`Trouble` is the VSCode "Problems" panel; `<leader>x` is its group.

| Key | Action |
|---|---|
| `<leader>xx` | Diagnostics (whole workspace) |
| `<leader>xX` | Diagnostics (current buffer only) |
| `<leader>xd` | Diagnostic at cursor (floating window) |
| `<leader>xs` | Symbols outline |
| `<leader>xl` | Location list |
| `<leader>xq` | Quickfix list |
| `<leader>xr` | LSP references (in Trouble) |
| `[x`/`]x` | Prev/next Trouble item |

---

## 9. Git

Three layers: inline hunk signs (gitsigns), a full Git panel (Neogit), and a
diff viewer (Diffview) — plus `lazygit` for anything else, if installed.

**Hunks** (`<leader>h`), active whenever you're in a git repo:

| Key | Action |
|---|---|
| `]h`/`[h` | Next/prev hunk |
| `<leader>hs` | Stage hunk |
| `<leader>hr` | Reset hunk |
| `<leader>hS`/`<leader>hR` | Stage/reset whole buffer |
| `<leader>hu` | Undo stage hunk |
| `<leader>hp` | Preview hunk |
| `<leader>hb`/`<leader>hB` | Blame line / toggle inline blame |
| `<leader>hd`/`<leader>hD` | Diff against index / against `~` |
| `ih` (text object) | Select inner hunk |

**Neogit & Diffview** (`<leader>g`):

| Key | Action |
|---|---|
| `<leader>gn` | Open Neogit (full status/commit UI, like VSCode's Source Control panel) |
| `<leader>gl` | Git log |
| `<leader>gp` | Git push |
| `<leader>gg` | Toggle **lazygit** in a floating terminal |
| `<leader>gd`/`<leader>gD` | Open/close Diffview |
| `<leader>gh` | File history (whole repo) |
| `<leader>gH` | File history (current buffer) |
| `<leader>gc`/`<leader>gB`/`<leader>gs`/`<leader>gS` | Telescope pickers: commits / branches / status / stash |

---

## 10. AI chat (Claude Code)

`claudecode.nvim` gives Neovim the same IDE integration as Anthropic's
official VSCode/JetBrains extensions: a sidebar chat, sending selections as
context, and native diff review when Claude proposes an edit. It drives the
`claude` CLI already logged into your Claude Pro account — no separate API
key needed.

| Key | Action |
|---|---|
| `<leader>ac` | Toggle Claude chat sidebar |
| `<leader>af` | Focus Claude chat |
| `<leader>am` | Select model |
| `<leader>ab` | Add current buffer to Claude's context |
| `<leader>as` (visual) | Send selection to Claude |
| `<leader>as` (in neo-tree) | Add the file under the cursor to context |
| `<leader>aa` | Accept Claude's proposed diff |
| `<leader>ad` | Reject Claude's proposed diff |
| `<leader>aq` | Stop Claude |

Workflow: open the sidebar with `<leader>ac`, chat normally, select code and
`<leader>as` to give it context, and when it proposes a change you'll see a
native Neovim diff — `<leader>aa`/`<leader>ad` to accept or reject.

---

## 11. Debugger (Run and Debug)

`nvim-dap` + `dap-ui`, with VSCode's exact function-key bindings. Adapters for
Python, Rust/C/C++ (codelldb), and JS install automatically via Mason on
first launch.

| Key | Action |
|---|---|
| `F5` | Start / continue |
| `Shift+F5` | Stop |
| `F9` | Toggle breakpoint |
| `F10` | Step over |
| `F11` | Step into |
| `Shift+F11` | Step out |
| `<leader>db` | Toggle breakpoint |
| `<leader>dB` | Conditional breakpoint (prompts for condition) |
| `<leader>dc`/`<leader>di`/`<leader>do`/`<leader>dO` | Continue / step into / step over / step out |
| `<leader>dt` | Terminate |
| `<leader>dr` | Toggle REPL |
| `<leader>dl` | Re-run last debug session |
| `<leader>du` | Toggle the debug UI (scopes/breakpoints/stacks/watches panel) |
| `<leader>de` | Evaluate expression under cursor (or visual selection) |

The debug UI auto-opens when a session starts and auto-closes when it ends.

---

## 12. Testing

`neotest` — VSCode's Testing panel. Adapters for Python (pytest), Rust,
Jest, and Neovim's own busted-style (plenary) tests.

| Key | Action |
|---|---|
| `<leader>Tt` | Run nearest test |
| `<leader>Tf` | Run all tests in file |
| `<leader>Ta` | Run entire test suite |
| `<leader>Td` | Debug nearest test (launches the debugger) |
| `<leader>Ts` | Stop running test |
| `<leader>TT` | Toggle test summary tree (sidebar) |
| `<leader>To` | Show output of nearest test |
| `<leader>TO` | Toggle persistent output panel |
| `]T`/`[T` | Jump to next/prev failed test |

---

## 13. Terminal

`toggleterm` — floating/split terminal, like VSCode's integrated terminal.

| Key | Action |
|---|---|
| `<C-\>` | Toggle last-used terminal |
| `<leader>tt` | Toggle terminal (float) |
| `<leader>tf`/`<leader>th`/`<leader>tv` | Terminal as float / horizontal split / vertical split |
| `<Esc><Esc>` (in terminal mode) | Exit to normal mode |

---

## 14. Breadcrumbs

`nvim-navic` shows the current function/class path in the winbar (top of each
editor pane) — VSCode's breadcrumb bar. No keybind — it just updates as you
move the cursor, for any file with an LSP attached. It's hidden in the
Explorer, terminal, Trouble, dap-ui, and neotest panels since those don't
need it.

---

## 15. UI toggles & dashboard

`<leader>u` is the UI group.

| Key | Action |
|---|---|
| `<leader>ud` | Toggle diagnostics on/off |
| `<leader>ul` | Toggle whitespace listchars |
| `<leader>uw` | Toggle line wrap |
| `<leader>us` | Toggle spellcheck |
| `<leader>un` | Toggle relative line numbers |
| `<leader>uc` | Toggle cursorline |
| `<leader>ub` | Toggle bufferline |

Other passive UI: `alpha` shows a start screen with quick actions when you
launch Neovim with no file; `nvim-notify` + `noice` handle pretty
notifications and the cmdline; `vim-illuminate` highlights other uses of the
symbol under your cursor; `todo-comments` highlights `TODO`/`FIXME`/`HACK`
in your code (`]t`/`[t` to jump between them, `<leader>ft` to list them);
`nvim-scrollbar` puts a minimap-style scrollbar with diagnostic marks on the
right edge.

---

## 16. Folding, quickfix, undo

| Key | Action |
|---|---|
| `za`/`zc`/`zo` | Toggle/close/open fold (standard Vim, treesitter-based here) |
| `[q`/`]q` | Prev/next quickfix item |
| `[Q`/`]Q` | First/last quickfix item |
| `<leader>u` | Toggle undo tree (visual undo history) |

---

## 17. Plugin management

This config uses Neovim 0.12's native `vim.pack` — no plugin-manager plugin.

| Command | Action |
|---|---|
| `:lua vim.pack.update()` | Update all plugins |
| `:lua vim.pack.del({'name'})` | Remove a plugin (after removing it from `lua/plugins/init.lua`) |

To add a plugin: add an entry to the `vim.pack.add({...})` list in
`lua/plugins/init.lua`, restart Neovim.

---

## 18. External dependencies

Some features shell out to system binaries. Check what you have:

```sh
which git rg fd lazygit claude cargo make
```

| Tool | Needed for | If missing |
|---|---|---|
| `git` | Gitsigns, Neogit, Diffview | Git features won't work |
| `rg` (ripgrep) | Live grep, grepprg | Installed — search works |
| `fd` | Faster file finding in Telescope | Falls back to slower `find`-based search |
| `lazygit` | `<leader>gg` | That one keymap won't launch anything until installed |
| `claude` (Claude Code CLI) | AI chat (§10) | Already installed and logged in — that's what you're using right now |
| `cargo` | Building `blink.cmp`'s Rust fuzzy-matcher | Falls back to a slower Lua matcher if missing |
| `make` | Building `telescope-fzf-native` | Falls back to Telescope's built-in sorter if missing |

Mason (`:Mason` to open its UI) auto-installs LSP servers, formatters,
linters, and debug adapters into `~/.local/share/nvim/mason/` — those don't
need to be on your system `$PATH` separately.
