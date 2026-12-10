# Neovim + tmux cheat sheet

Launch Neovim from the project root so project search, LSP, Git, and sessions use the right workspace.

## Find what you need

| If you want to... | Go to... |
| --- | --- |
| Open a file or search words in the project | [Find files and text](#find-files-and-text) |
| Jump to code, references, or errors | [Navigate code](#navigate-code) |
| Set breakpoints and inspect a running program | [Debug in Neovim](#debug-in-neovim) |
| Switch files, close a tab, or split the screen | [Manage files and windows](#manage-files-and-windows) |
| Stage, commit, push, review changes, or fix conflicts | [Work with Git](#work-with-git) |
| Open a shell, run Lazygit, or keep a server running | [Use terminals](#use-terminals) and [Use tmux](#use-tmux) |
| Ask Copilot to explain, fix, or test code | [Use Copilot](#use-copilot) |
| Look up Space menus and submenus | [Space Menu Index](#space-menu-index) |
| Check language support or formatting | [Languages and tools](#languages-and-tools) |
| Change colors or see why Cmd keys are not working | [Appearance and shortcuts](#appearance-and-shortcuts) |

**New to the key notation?** `Space` means press the spacebar, then the next keys. For example, `Space g g` means tap Space, then `g`, then `g`. `Ctrl` and `Alt` are held while pressing the next key. In Neovim, `jj` leaves insert mode. If you forget a shortcut, press `Space` and pause to see the available choices.

## Space Menu Index

Press `Space` and pause to open WhichKey. Press a prefix and pause again to see
its submenu. Uppercase keys require `Shift` and are distinct from lowercase
keys. This index summarizes the configured menus; WhichKey shows the live
commands for the current filetype and buffer.

| Prefix | Menu | Look here for |
| --- | --- | --- |
| `a` | Copilot | Chat, Plan/Agent/Autopilot, model, code actions, Keep/Undo/Stop, voice |
| `b` | Buffers | Pick and close open files |
| `c` | Code | LSP actions, imports, rename, symbol outline |
| `d` | Debug | Breakpoints, stepping, variable inspection, REPL, Go test debugging |
| `D` | Database | Database UI, add a connection, find a query buffer |
| `e` | Explorer | Snacks explorer sidebar (project tree) |
| `E` | Explorer (superfile) | superfile (`spf`) floating file manager — pick a file to open it in Neovim |
| `f` | Files | Find in current file, project text search, file search, recent files |
| `g` | Git | Lazygit, hunks, diffs, history, conflicts, push/pull |
| `h` | Harpoon | Pin files and jump between them |
| `m` | Markdown | In-buffer rendering and browser preview (Markdown buffers) |
| `n` | Navigation/messages | Back/forward history and notification history |
| `q` | Sessions | Restore, select, or stop saving a project session |
| `r` | REST requests | Run/replay requests, select environment (HTTP/REST buffers) |
| `s` | Search | Project text, files, buffers, symbols, diagnostics |
| `t` | Terminals | Open layouts, choose/rename sessions, send code to shell |
| `u` | UI options | Auto-save, word wrap, themes, and other display toggles |
| `w` | Windows | Splits, tabs, window navigation |
| `x` | Diagnostics | Browse and filter errors and warnings |
| `z` | Horizontal scroll | Move left/right when word wrap is off |

Filetype menus are conditional: `m` preview actions require a Markdown buffer,
`r` requires an `.http` or `.rest` buffer, and Go test actions under `d` require
a Go file. The tables below give the most-used exact shortcuts in each menu.

### Specialty menu shortcuts

| Keys | Action |
| --- | --- |
| `Space d b` / `Space d B` | Toggle a breakpoint / set a conditional breakpoint |
| `Space d c` / `Space d O` / `Space d i` / `Space d o` | Continue / step over / step into / step out |
| `Space d u` / `Space d e` / `Space d r` | Toggle debugger panels / evaluate here or selection / toggle REPL |
| `Space d g t` / `Space d g l` | Debug a Go test / debug the last Go test again |
| `Space D` / `Space D a` / `Space D f` | Toggle database UI / add connection / find query buffer |
| `Space h a` / `Space h h` | Pin current file / open Harpoon list |
| `Space h p` / `Space h n` | Previous / next Harpoon file |
| `Space 1` through `Space 4` | Jump to a numbered Harpoon file |
| `Space n l` / `Space n h` / `Space n d` | Last notification / notification history / dismiss notifications |
| `Space q s` / `Space q S` | Restore this project session / choose a session |
| `Space q l` / `Space q d` | Restore most recent session / stop saving the current session |
| `Space r r` / `Space r l` | Run / replay an HTTP request |
| `Space r n` / `Space r p` | Next / previous request in an HTTP file |
| `Space r i` / `Space r c` / `Space r e` | Inspect request / copy as curl / choose request environment |

`D` and capital letters mean hold `Shift`. REST shortcuts only appear in `.http`
and `.rest` files. Database actions open the database UI; add a saved connection
there before trying to run queries.

## Everyday editing

| Action | Keys |
| --- | --- |
| Escape insert or visual mode | `jj` |
| Command palette | `Space s C` |
| Find files | `Cmd-P` or `Space Space` |
| Find in current file | `Space f c` |
| Project text search | `Space f g` or `Space //` |
| Search word under cursor | `Space s w` |
| File explorer (Snacks sidebar) | `Space e` |
| File explorer (superfile float) | `Space E` |
| Jump to any row in the explorer and open it (inside the explorer) | `Space j`, then press the label shown on that row |
| Move several rows in the explorer | Use the relative numbers: `5j` / `12k`, then `Enter` or `l` |
| Undo / redo | `u` / `Ctrl-r` |
| Save | `Space w` |
| Delete to line start | `Cmd-Backspace` |
| Toggle word wrap | `Space u w` |
| Scroll horizontally | `Space z h` / `Space z l` (10 columns) |
| Toggle auto-save | `Space u a` |
| Check mode, Git branch, file, macro recording, date and time, cursor position (line:column) | Statusline at the bottom (kept minimal) |
| Markdown in-buffer / browser preview | `Space m p` / `Space m b` |
| Quit | `Space q` |

When Neovim opens to an empty unnamed buffer, the Snacks landing page appears
instead of `[No Name]`. It also appears when you return to an empty buffer.

## Find files and text

Use `Cmd-P` to open a file by name, or `Space Space` if the terminal does not pass Cmd keys to Neovim. Use `Space f c` to find text in the current file and `Space f g` or `Space / /` to search across the project. Type a few words to narrow results; press `Enter` to open a result and `Esc` to close the picker. Press `Space f` and pause to see these search actions in the WhichKey popup.

Search starts at the project root and respects `.gitignore`. `Space /` opens the search-options prefix: press `c` to toggle match case, `w` to toggle whole-word matching, or `/` to start project grep. In either grep picker, `Alt+C` and `Alt+W` toggle those options too. Settings are shared by both search scopes for the current Neovim session and stay active until toggled again. Both start off. The bottom bar shows the state as `Aa:on/off  W:on/off` (match case / whole word). `Space s w` (word under cursor) and `Space f g` honour the same options. Notifications confirm each change. `Space s w` searches for the word under the cursor. To search only the current directory, use `Space s G`.

## Debug in Neovim

The DAP core, debugger panels, inline variable values, and adapters are already
installed for the configured languages. Start Neovim from the project root and
open a source file. Use `:Mason` to check or install a language's debug adapter
if a launch configuration is missing.

1. Put the cursor on a line and press `Space d b` to toggle a breakpoint. Use
	`Space d B` to enter a conditional breakpoint expression.
2. Press `Space d c` to start or continue. Choose a launch configuration if
	Neovim offers a list. For Go tests, use `Space d g t`; repeat the last test
	with `Space d g l`.
3. The DAP UI opens when a session starts. The scopes panel shows local and
	captured variables, the stacks panel shows threads and frames, and the
	breakpoints panel lists your breakpoints. Inline virtual text may show values
	beside variables in the source buffer while execution is paused.
4. Step with `Space d O` (over), `Space d i` (into), and `Space d o` (out).
	`Space d c` resumes; `Space d P` pauses; `Space d t` terminates. `Space d j`
	and `Space d k` move down/up the stack frames.

Use `Space d e` to evaluate the expression under the cursor, or a visual
selection. For persistent watches, focus the Watches panel, enter Insert mode,
type an expression, and press Enter. In that panel, `e` edits a watch and `d`
removes it. `Space d r` toggles the DAP REPL; enter an expression there to
inspect its result. The DAP UI also includes a Console panel for debugger output
and integrated-terminal sessions; it is separate from the normal shell terminal
(`Space t t`). Press `Space d u` to toggle the panels manually. Press `Space d`
and pause to see the debugger actions in WhichKey.

## Navigate code

| Action | Keys |
| --- | --- |
| Definition | `F12` or `gd` |
| References | `Shift-F12` or `gr` |
| Implementation | `gI` |
| Type definition | `gy` |
| Hover docs | `K` |
| Rename symbol | `Space c R` |
| Quick fix / code action (like VS Code `Cmd-.`, e.g. add missing import) | `Space c q` or `Space c a` |
| Back / forward | `Cmd-J` / `Cmd-K` or `Space n b` / `Space n f` |
| Symbol outline | `Space c s` |
| Diagnostics list / current buffer diagnostics | `Space X x` / `Space X X` |
| Show / hide error and warning markers (on by default; unresolved symbols are underlined) | `Space u d` |
| Show / hide inline type hints (off by default) | `Space u h` |

When a language server is attached, `gr` finds references to a symbol; project text search is a fallback when no language server is available. Check attached servers with `:LspInfo`.

## Manage files and windows

| Action | Keys |
| --- | --- |
| Next / previous buffer | `Shift-L` / `Shift-H` |
| Switch open buffers (normal-mode picker) | `Space b` |
| Pick an open buffer | `Space b b` |
| Pick a buffer to close | `Space b d` |
| Close current buffer | `Space b D` |
| Close current buffer (shortcut) | `Space x` |
| Close other buffers | `Space b c` |
| Close buffers left / right | `Space b l` / `Space b r` |
| Add file to Harpoon | `Space h a` |
| Harpoon menu | `Space h h` |
| Jump to Harpoon file 1-4 | `Space 1` through `Space 4` |
| Vertical / horizontal split | `Space w v` / `Space w s` |
| Move between splits | `Ctrl-h/j/k/l` |
| New tab | `Space w t` |
| Close window | `Space w c` |
| Keep only current window | `Space w o` |

The `×` on a file tab closes that file. `Space b d` lets you choose a file to close; `Space b D` and `Space x` close the current file. The `Space b` buffer picker opens in normal mode with relative line numbers, so you can type e.g. `3j` or `5k` and press `Enter` to switch. These close file buffers, not split windows. Use `Space w c` to close a split.

In Telescope, press `Tab` to select several files, then `Ctrl-Q` to send them to
quickfix. Use `:copen` to inspect the list and `:cfdo edit` to open the selected
files in sequence. Harpoon is better for a small set of files you revisit often.

## Use terminals

| Action | Keys |
| --- | --- |
| Toggle floating terminal | `Ctrl-`` or `Space t t` |
| Horizontal terminal | `Space t h` |
| Vertical terminal | `Space t v` |
| Terminal in a full tab | `Space t f` |
| New terminal | `Space t n` |
| Pick / rename terminal session | `Space t P` / `Space t N` |
| Lazygit floating UI | `Space g g` |
| Send current line | `Space t s` |
| Send visual selection | `Space t s` in visual mode |
| Return to normal mode without closing terminal | `Esc` |
| Hide terminal, keep session alive | `Ctrl-q` |
| Move from terminal to split | `Ctrl-h/j/k/l` |

`Space t n` creates a named floating shell. `Space t P` switches between open
sessions; `Space t N` renames the active session. The title bar shows the
session name and its `Esc` / `Ctrl-q` controls.
`:terminal` opens in the current file's folder (falls back to the working directory for unnamed/special buffers;
the window's own working directory is not changed). `jj` exits terminal mode only in Neovim's built-in `:terminal`; Lazygit and other
plugin terminals receive `jj` as input.

## Use Copilot

When Neovim runs inside VS Code through `vscode-neovim`, `Space a c` opens the
native VS Code Copilot Chat. Standalone Neovim uses CopilotChat.nvim instead.

| Action | Keys |
| --- | --- |
| Accept inline suggestion | `Tab` |
| Accept word / line | `Ctrl-Right` / `Ctrl-Down` |
| Next / previous suggestion | `Alt-]` / `Alt-[` |
| Copilot Chat | `Space a c` |
| Choose model | `Space a m` |
| Choose mode | `Space a M` |
| New chat / reload skills | `Space a n` / `Space a L` |
| Save / load chat history | `Space a s` / `Space a h` |
| Show active model and mode | `Space a S` |
| Open Plan mode | `Space a P` |
| Open chat in Autopilot mode | `Space a A` |
| Keep nearest Copilot diff | `Space a k` |
| Undo source-buffer change | `Space a u` |
| Stop active response | `Space a x` |
| Voice prompt (macOS Dictation) | `Space a v`, then `Ctrl-S` to send |
| Explain / fix selection | `Space a e` / `Space a f` |
| Generate tests | `Space a t` |
| Review selection | `Space a r` |
| Ask inline | `Space a i` |

Run `:Copilot auth` once: it copies a code to your clipboard and shows a
github.com/login/device popup; paste the code there and approve. Then run
`:Copilot status` to confirm. Until you sign in there are no inline suggestions
and the chat won't answer. Inline suggestions appear as dim ghost text while you
type (hidden while the completion menu is open). `Space a c` opens the chat as a
right-hand sidebar (40% width) with the current mode and model in its title bar.

New chats start in Autopilot: workspace reads, searches, edits, and shell
commands run without per-call approval; URL fetches still require approval. Ask
mode disables callable tools. Plan mode reads workspace context without editing
or running shell commands. Agent mode asks before tool calls. Project
instructions are read from `.github/copilot-instructions.md`,
`copilot-instructions.md`, and `AGENTS.md` when present. Choose a model that
supports tool calls for Agent or Autopilot. The chat winbar shows the active mode
and model. Keep applies the nearest suggested diff; Undo uses Neovim undo in the
source buffer. Press `Enter` in the chat input to submit a prompt, including
dictated text opened with `Space a v`.
Skills from workspace and user skill directories, plus installed VS Code
extensions, are available as slash prompts. Type `/` and press `Tab` to browse
them; for example, use `/find-skills`. `Space a L` reloads skill files,
`Space a n` starts a clean conversation, and `Space a s` / `Space a h` save and load
named history. Older prompts and tool messages fold automatically.

## Extra search tools

Neovim uses Telescope with `fd` for files and `rg` for text. Search respects
ignore files and starts at the detected project root. Useful direct commands:

- `:Telescope find_files`
- `:Telescope live_grep`
- `:Telescope buffers`
- `:Telescope commands`
- `:Telescope diagnostics`

The standalone `fzf` executable is also installed for shell workflows. In a
shell, `fzf` filters a list interactively; pipe files or history into it, for
example `rg --files | fzf`.

## Work with Git

| Action | Shortcut |
| --- | --- |
| Open Git changes (Lazygit, like VS Code Source Control) | `Space g g` |
| Stage block at cursor / selected lines | `Space g s` |
| Stage whole current file | `Space g S` |
| Unstage file in Lazygit | Select file, press `Space` |
| Discard current block / unstaged file changes | `Space g h r` / `Space g h R` |
| Pull with rebase / push | `Space g j` / `Space g k` |
| Open Fugitive status / stage current file | `Space g F` / `Space g w` |
| Diff changes / file history / repo history | `Space g D` / `Space g H` / `Space g R` |

To stage only a block, put the cursor in it and press `Space g s`. Or select
the lines with `V` (whole lines) or `v` (characters), then press the same keys.
To stage the whole file, press `Space g S`. These match VS Code's **Stage
Hunk/Selected Ranges** and **Stage Changes** actions. `Space g g` opens Lazygit,
the closest match to the Source Control view; press `?` there for its shortcuts.

**Unstage** keeps your edits but removes them from the next commit. In Lazygit,
select the staged file and press `Space`. Git equivalent: `git restore --staged
-- <file>`. **Discard** removes edits. `Space g h r` discards the current block;
`Space g h R` discards unstaged edits in the current file. To restore a file
completely to the latest commit, including discarding staged changes, run
`:Git restore --source=HEAD --staged --worktree -- <file>` in Neovim. This is
destructive; inspect the file first.

The Git commands above are equivalents, not necessarily the exact subprocess
for each plugin action. Lazygit and Fugitive run Git operations; Gitsigns reads
diffs and stages selected patches. No Git hook is involved.

## Languages and tools

| Working on... | Included support |
| --- | --- |
| JavaScript, TypeScript, React | Language server, ESLint, Prettier, Tailwind, Emmet and JSX tag closing |
| Lua / this Neovim config | Lua language server and Stylua formatter |
| Go | `gopls`, Go imports/formatting and debugger support |
| Python | Pyright, Ruff and debugger support |
| C# / .NET | OmniSharp, C# formatter and debugger support |
| JSON, YAML, TOML, Docker | Language servers, schemas or file-specific support |

Open a file in a supported project to activate its language tools. Blink shows
completion suggestions and documentation as you type; press `Ctrl-Space` to
open suggestions manually. TypeScript inlay hints show parameter, property,
return, and variable types. Use `Space c M` to add missing imports and `Space c o`
to organize imports. For Markdown, files open as plain text; `Space m p` toggles a VS Code–style
rendered view (headings, code blocks, tables) inside the buffer; `Space m b` opens a live browser preview. `Space c a` opens
code actions, `Space c R` renames a symbol, and `Space c f` formats when a
formatter is available. `:Mason` shows installed tools; `:LspInfo` shows active
language servers. Diagnostics appear inline and in `Space X x`.

## Appearance and shortcuts

Dracula is the dark theme (same as VS Code) and GitHub Light is the plain light
theme. Switch with `Space u D` (Dracula) or `Space u L` (GitHub Light). To change
the startup theme, edit `colorscheme` in `lua/plugins/ui.lua`.

Comments use your VS Code comment colour (`#00fffb`) and Python docstrings use
`#93ffd8`; edit `overrides` for Dracula in `lua/plugins/ui.lua` to change them.

Indent levels are tinted in alternating colours (like the VS Code indent-rainbow
extension). Dracula is transparent by default so your terminal background shows
through; `Space u B` toggles transparency. The tab bar uses slanted, Dracula-coloured tabs (purple active tab on a dark strip), a `●` for modified files, LSP error/warning counts and
an Explorer offset; the statusline has rounded ends, git diff, diagnostics, the
active LSP and filetype. Icons are brightened (lightened ~35%) on dark themes. File icons are full-colour images from real-icons.nvim in Ghostty/Kitty (font icons elsewhere); run `:RealIcons` for status, `:RealIcons packs` to preview/switch packs (needs `magick`). File and folder icons are shown everywhere: the snacks explorer and pickers, Telescope, bufferline, the Harpoon menu (`Space h h`) and path completion. They use each language's own colour (nvim-web-devicons), folders are yellow, and test files (`*.test.*`, `*.spec.*`, `*_test.go`, `test_*.py`) get a green flask icon. File pickers
(`Space Space`, `Space b`, `Space f g`) show relative line numbers in the results:
press `Esc` for normal mode, type a count with `j` / `k` (for example `4j`), then
`Enter`.

### Cmd keys in VS Code and Ghostty

When the VS Code terminal has focus, `Cmd+J`, `Cmd+K`, `Cmd+P`,
`Cmd+Shift+F`, and `Cmd+Backspace` are forwarded to Neovim (works inside tmux
too). `Cmd+Backspace` deletes to the start of the current line. macOS Terminal never sends Cmd keys to programs, so run Neovim in **Ghostty**
instead: its config (`~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`)
sends the same sequences as the VS Code terminal, so `Cmd+J` / `Cmd+K` / `Cmd+P` /
`Cmd+Shift+F` / `Cmd+Backspace` work there. In macOS Terminal use the `Space`
alternatives below, or `Ctrl-o` / `Tab` for native back / forward.
In a plain shell these keys do nothing useful. Click the editor area to use VS Code's own bindings. If the mappings do not work in the terminal, use `Space n b` / `Space n f` for back / forward, `Space Space` to find a file, and `Space / /` to search text.

### If a shortcut is missing

Press `Space` and pause: which-key shows available actions. The command picker is `Space s C`; search there when you know what a command does but not its shortcut. For a full list, run `:WhichKey`.

## Use tmux

Start or reattach the work session with `tmux new -A -s work`. The config lives
at `~/.tmux.conf` and uses `Ctrl-B` as its prefix. Splits, pane moves and resizes also have
direct `Option` shortcuts (no prefix) that work while Neovim is running in the pane.

| Action | Keys |
| --- | --- |
| Split left/right | `Option-\` (or `Prefix` then `|` / `%`) |
| Split top/bottom | `Option--` (or `Prefix` then `-` / `"`) |
| Navigate panes | `Option-h/j/k/l` (or `Prefix` then `h/j/k/l`) |
| Resize pane | `Option-Shift-H/J/K/L` (or `Prefix` then `H/J/K/L`) |
| New window | `Prefix` then `c` |
| Next / previous window | `Prefix` then `n` / `p` |
| Rename window | `Prefix` then `,` |
| Detach | `Prefix` then `d` |
| Reload config | `Prefix` then `r` |
| Workspace layout (files + shell, plus a `dev` window) | `Prefix` then `W` |
| Jump to window N | `Prefix` then `1`-`9` |
| Zoom / unzoom pane | `Prefix` then `z` |
| Show pane numbers | `Prefix` then `q` |
| Close pane / window | `Prefix` then `x` / `&` |
| List sessions / windows | `Prefix` then `s` / `w` |
| Enter copy mode (vi keys) | `Prefix` then `[` |
| Select / copy to macOS clipboard (copy mode) | `v` / `y` (mouse drag also copies) |
| Copy tmux buffer to clipboard | `Prefix` then `Ctrl-y` |

`Prefix` is `Ctrl-B`. Mouse is on: click to focus panes and drag borders to
resize. Option keys need Ghostty's `macos-option-as-alt`. The status bar at the
bottom of tmux shows the session, a PREFIX badge, windows, pane count, folder and
clock. Image file icons (real-icons.nvim) work inside tmux because
`allow-passthrough` is on.

Use Neovim's integrated terminal for short-lived commands and tmux for shells,
servers, logs, or long-running processes that should survive closing Neovim.
