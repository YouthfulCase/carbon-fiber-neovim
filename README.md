# carbon-fiber-neovim

Super lightweight neovim configuration.
**NO PLUGINS REQUIRED** — everything is plain Lua on top of the neovim standard library.

Press `:Help` inside neovim for the keybinding cheat sheet.

## Features

| Area | What you get |
| --- | --- |
| **File tree** | `<space>` toggles a 30 column tree with nerd font icons, live refresh through libuv watchers, and `a` / `r` / `d` to create, rename and delete |
| **Status line** | Window id, current mode with its own colour, modified flag, git branch and file name |
| **Auto pairs** | `" ' ( [ { <` insert the closing character, `<backspace>` removes both sides at once |
| **LSP** | Native `vim.lsp` completion, diagnostics with virtual text, hover, definition, references, snippet aware `<cr>` |
| **Floating windows** | One shared themed float used by every feature, it closes itself when you leave it |
| **Macros checker** | `:Macros` dumps registers `a`–`z` with their type and content |
| **Scratch window** | `:Scratch` opens a throwaway float, geometry is configurable |
| **Error log** | Every module is loaded through a `pcall` wrapper, failures are collected in `:Err` instead of breaking the config |
| **Icons** | Per file type nerd font glyph and colour, reused by the file tree |

## Requirements

- **Neovim >= 0.12** — the config uses `vim.snippet`, `vim.lsp.completion` and `completeitemalign`.
- **A Nerd Font** — the file tree icons and the `0xProto Nerd Font Propo` guifont setting expect one.
- **Neovide** *(optional)* — `global_options.lua` only sets opacity, scale and padding, which are Neovide specific.
- **git** *(optional)* — used by the status line to show the current branch.
- **Language servers** *(optional)* — `clangd`, `lua-language-server`, `slangd` and `bash-language-server` are started per filetype. `shellcheck` and `shfmt` are picked up by `bash-language-server` when they are on `PATH`.

## Installation

Back up an existing configuration first, then clone into the neovim config directory.

```sh
# linux / macos
git clone https://codeberg.org/YouthfulCase/carbon-fiber-neovim.git ~/.config/nvim

# windows (powershell)
git clone https://codeberg.org/YouthfulCase/carbon-fiber-neovim.git $env:LOCALAPPDATA\nvim
```

Start neovim in an empty directory: the file tree starts at the current working directory and follows the file you open.

## Layout

```
.
├── init.lua                  loads every module through err_handler.pcall
├── lua
│   ├── features
│   │   ├── auto_pair.lua     bracket completion and smart backspace
│   │   ├── file_tree.lua     file explorer window
│   │   ├── help.lua          :Help keybindings float
│   │   ├── lsp.lua           servers, completion and diagnostics
│   │   ├── macros_checker.lua
│   │   ├── multi_cursor.lua  placeholder
│   │   ├── scratch.lua       :Scratch float
│   │   └── status_line.lua   statusline renderer
│   ├── globals
│   │   ├── file_types.lua    nerd font icons and colours
│   │   ├── global_keymaps.lua
│   │   ├── global_options.lua
│   │   └── global_styles.lua highlight groups
│   └── utilities
│       ├── err_handler.lua   pcall wrapper, :Err buffer
│       ├── get_content.lua   cursor helpers
│       ├── notice_window.lua shared floating window
│       └── stack.lua         stack used by the tree traversal
├── LICENSE
└── README.md
```

## Keybindings

### General — normal mode

| Key | Action |
| --- | --- |
| `<c-s>` | `:w` plus `:mkview`, save and update the view |
| `<c-q>` | `:q!`, quit without saving |
| `sw` | split the window below |
| `sd` | split the window on the right |
| `<tab>` | toggle `number` and `relativenumber` |
| `<c-e>` | clear the search highlight |
| `<space>` | toggle the file tree |
| `\` | toggle diagnostics virtual text, signs and underline |

### Motion — normal mode

| Key | Action |
| --- | --- |
| `<left>` `<right>` | `h` / `l` |
| `<up>` `<down>` | `k` / `j` |
| `<c-left>` `<c-right>` | focus the window on the left or right |
| `<c-up>` `<c-down>` | focus the window above or below |

### File tree — buffer local

| Key | Action |
| --- | --- |
| `<enter>` or `<2-LeftMouse>` | open the file, or enter the directory |
| `j` | enter the directory under the cursor, the path line goes up |
| `<c-r>` | refresh the tree |
| `a` | create a file, or a directory when the name ends with `/` |
| `d` | delete the entry, asks for confirmation |
| `r` | rename the entry |

Opening a file reuses an existing window, and asks which one to use when several are open.

### Insert mode

| Key | Action |
| --- | --- |
| `"` `'` `(` `[` `{` `<` | insert the matching pair and jump inside |
| `<backspace>` | delete both sides of a pair at once |
| `<cr>` | accept the completion, stop an active snippet, or insert a newline |
| `<c-space>` | trigger completion, set once a server attaches |

### LSP — buffer local, after `LspAttach`

| Key | Action |
| --- | --- |
| `K` | hover documentation |
| `gd` | go to definition |
| `gr` | list references |
| `<c-f>` | format the buffer, when the server supports it |

## Commands

| Command | Action |
| --- | --- |
| `:Help` | open the keybindings float |
| `:Scratch [row] [col] [width] [height]` | open a scratch float, defaults to `1 3 70 35` |
| `:Macros` | show the content of registers `a`–`z` |
| `:Err` | show the errors collected while loading |

## Configuration notes

**Options** live in `lua/globals/global_options.lua`: relative numbers, `shiftwidth` and `tabstop` at 4, no wrap, underlined cursor line, `ignorecase` with `smartcase`, indent folding, a bordered completion popup and the Neovide opacity and padding values.

**Colours** live in `lua/globals/global_styles.lua` as highlight groups, keyed by name so they can be swapped as a unit. Per filetype icon colours are derived from `file_types.lua` and registered as `FileTreeIcon_<color>` groups.

**Language servers** are declared in `lua/features/lsp.lua`. Adding one is a matter of appending a `FileType` autocmd entry with the server name, its command and the markers used to find the project root.

**Floating windows** are all created by `lua/utilities/notice_window.lua`, which keeps a single float alive at a time, closes it on `WinLeave` and disables the cursor line inside it.

## License

[MIT](LICENSE) © 2026 YouthfulCase
