# Neovim bindings

Space is the global leader. **`SPC m` is the local leader**: its bindings belong
to the current filetype. Which-key shows the available commands after a prefix.

Bindings follow [Doom's defaults](https://github.com/doomemacs/modules/blob/main/modules/config/default/%2Bevil-bindings.el)
where the installed plugins provide an equivalent.

The Doom-inspired modeline uses `lualine.nvim`: a single global statusline in
Molokai colors showing mode, Git branch/changes, relative file path, diagnostics,
filetype, and cursor position. `[+]` marks unsaved changes and `[RO]` marks a
read-only file. No Nerd Font is required.

`smear-cursor.nvim` animates cursor movement with its default settings. Toggle
the effect with `:SmearCursorToggle`.

## Configuration layout

`init.lua` loads these modules in order: options, Lazy/plugin setup, LSP
activation, and keymaps. Leaders are set before plugins load.

| Location | Contents |
| --- | --- |
| `lua/config/options.lua` | Editor options and leader keys |
| `lua/config/lazy.lua` | Lazy bootstrap and plugin imports |
| `lua/config/lsp.lua` | Shared capabilities and server activation |
| `lua/config/keymaps.lua` | Global bindings and LSP buffer-local bindings |
| `lua/config/projects.lua` | Root detection, project discovery, and project pickers |
| `lua/config/tasks.lua` | Compile and repeat-task helpers |
| `lua/plugins/ui.lua` | Colorscheme, modeline, and cursor effects |
| `lua/plugins/editor.lua` | Completion, tasks, REPL, Git, hints, and Telescope |
| `lua/plugins/lsp.lua` | Mason and language-server plugins |
| `lua/plugins/treesitter.lua` | Parser installation, highlighting, and indentation |
| `lsp/`, `ftplugin/` | Per-server settings and language-local bindings |

## Global bindings

| Keys | Action |
| --- | --- |
| `SPC SPC`, `SPC p f` | Find project files |
| `SPC .`, `SPC f f`, `SPC f F` | Find files from the buffer's directory (`C-n` creates the typed path) |
| `SPC ,`, `SPC b b` | Switch buffers |
| `` SPC ` ``, `SPC b l` | Alternate buffer |
| `SPC /`, `SPC s p` | Search project |
| `SPC *` | Search word under cursor in project |
| `SPC s s`, `SPC s b` | Search buffer |
| `SPC s d` | Search buffer's directory |
| `SPC s i`, `SPC c j` | Document/workspace symbols |
| `SPC '` | Resume last Telescope picker |
| `SPC f r`, `SPC f p` | Recent files / Neovim configuration files |
| `SPC f s`, `SPC b s`, `SPC b S` | Save / save / save all |
| `SPC f y`, `SPC f Y` | Copy absolute / project-relative file path |
| `SPC g b` | Show full Git blame for the current line |
| `SPC b n/p`, `SPC b ]/[` | Next/previous buffer |
| `SPC b d`, `SPC b k` | Delete buffer with unsaved-change confirmation |
| `SPC b N` | New buffer |
| `SPC c a/r/f/o` | Code action / rename / format / organize imports |
| `SPC c d/D/i/t/k` | Definition / references / implementation / type / docs |
| `SPC c x`, `SPC e`, `[d`, `]d` | Diagnostics list / detail / previous / next |
| `SPC h h` | Neovim help |
| `SPC p p`, `SPC p F` | Switch known project / find file in another discovered project |
| `SPC w h/j/k/l` | Focus left/down/up/right window |
| `SPC w H/J/K/L` | Move window to far left/bottom/top/far right, changing split orientation as needed |
| `SPC w v/s`, `SPC w d`, `SPC w o` | Vertical/horizontal split / close / close others |
| `SPC q q` | Quit with unsaved-change confirmation |

`gd`, `gD`, `gr`, `gi`, and `K` retain their LSP meanings. Code actions and
formatting also work on visual selections. Formatting uses the attached LSP;
project-local Prettier and ESLint are not configured yet. Telescope and Blink
accept `C-j`/`C-k` for selection. Telescope's `fd`/ripgrep backends respect
`.gitignore`; generated directories such as `build/`, `target/`, `.gradle/`,
and `node_modules/` are additionally filtered from all pickers. In the `SPC .`
file picker, type a new path and press `C-n` to open it with `:edit`; it is
created on the first save.

## Tasks

| Keys | Action |
| --- | --- |
| `SPC c c`, `SPC c C` | Prompt for shell command / repeat latest task at current cwd |
| `SPC p c`, `SPC p C` | Prompt for shell command / repeat latest task at project root |
| `SPC p R` | Select a project task |
| `SPC o l`, `SPC o t` | Toggle task list / open terminal |

Use the shell prompt for commands such as `./gradlew test`, `newt test`, or
`npm run build`. Overseer provides npm and Cargo templates; this version does
not provide a Gradle task-discovery template. Task reruns select the newest task
whose working directory matches the requested directory. Coding-agent sessions
can stay in the external terminal.

## Language bindings (`SPC m`)

### Clojure

| Suffix | Action |
| --- | --- |
| `e b`, `e d`, `e e` | Evaluate buffer / root form / current form |
| `e r` (Visual) | Evaluate selection |
| `g g`, `h d` | Definition / documentation |
| `m`, `M` | Macroexpand once / all |
| `r r`, `n r` | Refresh changed namespaces |
| `r b` | Open Conjure log |
| `t t`, `t n`, `t l` | Test at cursor / namespace tests / loaded tests |
| `c f`, `c d` | Connect using port file / disconnect |
| `l s`, `l v`, `l q` | Log split / vertical split / close log windows |

These use Conjure, not CIDER. `e e` evaluates the form at the cursor rather than
the preceding sexp, and the log is not an interactive CIDER REPL. Connect to your
project's nREPL for its dependencies and middleware; Conjure's default Babashka
fallback is retained. Refresh and test actions require the relevant server
support. `K` still opens documentation. Non-conflicting
Conjure defaults remain available, including in Fennel buffers.

### Rust

| Suffix | Cargo task |
| --- | --- |
| `b b`, `b B` | build / bench |
| `b c`, `b C` | check / clippy |
| `b d`, `b D` | doc / doc --open |
| `b f`, `b r` | fmt / run |
| `t a` | test |

These call Overseer's existing Cargo templates, which locate `Cargo.toml` from
the buffer. No test-at-cursor mapping is configured.

### Java

| Suffix | Command |
| --- | --- |
| `c` | JdtCompile |
| `u` | JdtUpdateConfig |
| `R` | Restart JDTLS using the current project-root configuration |

Doom's Java test/debug suffixes `t t/a/d/D` remain unbound until Java debug/test
extensions and debugger integration are enabled. JDTLS alone manages Java;
Mason does not automatically activate a second Java server.

## Setup and possible additions

`nvim-lspconfig` supplies server launch defaults; files in `lsp/` override their
settings. Mason installs the existing server set. Project roots use tiered
`vim.fs.root()` markers: the Git root wins over workspace markers, which win
over nested module manifests such as `build.gradle` and `package.json`. The
project picker discovers Git repositories asynchronously with `fd` (falling
back to `find`). Treesitter requires the Homebrew
`tree-sitter-cli` package and installs missing parsers asynchronously; reopen the
buffer after first installation if highlighting has not started. JSONC uses the
JSON parser. Gradle Groovy files use the Groovy parser.

Useful additions to evaluate separately:

- Conform with project-local Prettier, plus ESLint integration.
- YAML/JSON language servers for schemas and completion.
- A diff-review tool for reviewing agent changes.
- Java debug/test extensions and Rust test-at-cursor support.
- Clojure LSP and structural editing.
