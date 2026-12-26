# Pragtical IDE: spec and plan

## 1. Goal
Quill: a light, mouse-friendly editor with Kickstart-style Neovim keys, built as a fork of Pragtical that ships its own plugins, colours and defaults. Git stays in the terminal. The UI is restyled as a dark, neon, Finder-like layout.

## 2. Pragtical spec
| Item | Detail |
|---|---|
| Repo | https://github.com/pragtical/pragtical |
| Site | https://pragtical.dev |
| Version checked | 3.15.0 (2026-11-14) |
| Built with | Lua and C on SDL, LuaJIT first |
| Footprint (project's figures) | about 50 MB RAM, 10 MB disk |
| Platforms / licence | Linux, Windows, macOS / MIT |
| Built in | tree view, file finder, project search, autocomplete, diff view, workspace, code folding, settings UI |
| Plugin manager | https://github.com/pragtical/plugin-manager (`pragtical pm`) |

## 3. Plugins and repos
Base URLs used below:
- CORE = https://github.com/pragtical/pragtical/tree/master/data/plugins
- PLUG = https://github.com/pragtical/plugins/tree/master/plugins

| Plugin | Purpose | Repo |
|---|---|---|
| lsp | LSP client | https://github.com/pragtical/lsp |
| lsp-servers (`lsp_*`) | server setup | https://github.com/pragtical/lsp-servers |
| lintplus | diagnostics | https://github.com/pragtical/lintplus |
| snippets, lsp_snippets | snippets | https://github.com/vqns/lite-xl-snippets |
| formatter | format | https://github.com/pragtical/formatter |
| ghostty | terminal (needs LuaJIT and SDL3) | https://github.com/pragtical/ghostty |
| vim | modal editing | https://github.com/mini-lite/vim |
| wakatime | time tracking | https://github.com/Akshatoff/lite-xl-wakatime |
| nerdicons, indentguide, autoinsert, bracketmatch, colorpreview, editorconfig | comfort | PLUG |

WakaTime: the plugin is written for Lite XL, so it must be tested on Pragtical. It needs `wakatime-cli` and `~/.wakatime.cfg`. Read the code before installing, as it handles your API key.

## 4. Language support
| Language | Highlighting | LSP | Formatter |
|---|---|---|---|
| Python | CORE `language_python` | `lsp_python` | `ruff` |
| Go | `language_go` | `lsp_go` | `golang` |
| Zig | `language_zig` | `lsp_zig` | `zigfmt` |
| C | CORE `language_c` | `lsp_c` | `clangformat` |
| Rust | `language_rust` | `lsp_rust` | `rustfmt` |
| JS / TS | CORE `language_js`, plus `language_ts`, `language_jsx`, `language_tsx` | `lsp_typescript` | `prettier` |
| Bash | `language_sh` | `lsp_bash` | `shformat` |
| SQL | `language_psql` (PostgreSQL) | none bundled | `sqlformatter` |
| YAML | `language_yaml` | `lsp_yaml` | `prettier` (check YAML patterns) |
| TOML | `language_toml` | manual (Taplo) | manual (Taplo) |
| Dockerfile | `language_containerfile` | manual | none |
| .env | `language_env` | none | none |
| Lua (plugin work) | CORE `language_lua` | `lsp_lua` | `styluaformatter` |

Non-core `language_*` plugins live in PLUG, except `language_containerfile`: https://github.com/FilBot3/lite-xl-language-containerfile

## 5. Key mappings (upstream Kickstart, leader = Space)
Source: https://github.com/nvim-lua/kickstart.nvim. Compare with your own fork.

| Keys | Action | Pragtical target |
|---|---|---|
| Esc | clear search highlight | Vim plugin |
| Ctrl-h/j/k/l | focus left/down/up/right | split focus commands |
| Esc Esc (terminal) | leave terminal mode | terminal plugin |
| Space q | diagnostics list | lintplus / lsp |
| Space f | format | `formatter:format-doc` |
| Space s f | search files | file finder |
| Space s g | grep project | project search |
| Space s w | grep current word | project search (glue code) |
| Space s d | search diagnostics | lsp |
| Space s r | resume search | custom |
| Space s . | recent files | custom |
| Space s c / s k | commands / keymaps | command palette |
| Space s h / s s | help / picker list | skip |
| Space s n | search editor config | custom |
| Space Space | open buffers | custom |
| Space / | search this file | find in document |
| Space s / | search open files | custom |
| g r d | definition | lsp |
| g r D | declaration | lsp, check support |
| g r r | references | lsp |
| g r i | implementation | lsp |
| g r t | type definition | lsp |
| g r n | rename | lsp |
| g r a | code action | lsp, check support |
| g O / g W | document / workspace symbols | lsp |
| Space t h | toggle inlay hints | check support |
| Ctrl-y, Ctrl-n, Ctrl-p | accept / next / previous completion | autocomplete keys |
| ] c / [ c, Space h*, Space t b/w | Git hunks and blame | skip (terminal Git) |

## 6. Colour palette: "Taipei Neon"
Matched by eye to your wallpaper. One background is shared by editor and terminal.

| Role | Hex |
|---|---|
| Background | #090911 |
| Panel (lighter) | #151522 |
| Panel (darker) | #06060C |
| Line highlight | #151522 |
| Selection | #3A2470 |
| Text | #E4E6FF |
| Comment | #8582BC |
| Accent / caret (cyan) | #2EF2E2 |
| Keyword (hot pink) | #FF4FA3 |
| Type (cyan) | #2EF2E2 |
| Function (bright yellow) | #FFE45C |
| String (neon green) | #4DF59B |
| Number (orange) | #FF9A52 |
| Literal (purple) | #C58BFF |
| Operator (sky blue) | #6FC3FF |
| Error (red) | #FF5563 |

Save as `~/.config/pragtical/colors/taipei_neon.lua`:

```lua
local style = require "core.style"
local common = require "core.common"
local function c(h) return { common.color(h) } end

style.background  = c "#090911"
style.background2 = c "#06060C"
style.background3 = c "#151522"
style.text = c "#E4E6FF"
style.caret = c "#2EF2E2"
style.accent = c "#2EF2E2"
style.dim = c "#8582BC"
style.divider = c "#151522"
style.selection = c "#3A2470"
style.line_highlight = c "#151522"
style.line_number = c "#4E4A8A"
style.line_number2 = c "#E4E6FF"

local s = style.syntax
s.normal = c "#E4E6FF"
s.symbol = c "#E4E6FF"
s.comment = c "#8582BC"
s.keyword = c "#FF4FA3"
s.keyword2 = c "#2EF2E2"
s["function"] = c "#FFE45C"
s.string = c "#4DF59B"
s.number = c "#FF9A52"
s.literal = c "#C58BFF"
s.operator = c "#6FC3FF"

style.error = c "#FF5563"
```

Load it from `init.lua` with `core.reload_module("colors.taipei_neon")`.
The ghostty plugin follows the editor theme. In Konsole, set the background to `11,10,43` and text to `228,230,255`.

## 7. Repo: Quill
| Item | Detail |
|---|---|
| Remote | `git@github.com:nritter26/quill.git` |
| Base | fork of `pragtical/pragtical`, default branch `master` |
| Push style | direct to `master` |
| Commits | one commit per step, plain messages, no tool names or AI references |
| Platforms | Linux: Ubuntu and NixOS |
| Logo | `assets/logo.png` (the Quill feather logo), used as it is (the white parts are part of the logo) |

Repo layout:

| Path | Purpose |
|---|---|
| `data/plugins/kickstart_keys.lua` | key mappings in section 5 |
| `data/plugins/flash.lua` | jump labels |
| `data/plugins/quill_ui.lua` | Finder-like neon UI (section 9) |
| `data/plugins/quill_defaults.lua` | theme, editor defaults, no user `init.lua` needed |
| `data/colors/taipei_neon.lua` | theme |
| `data/plugins/<name>/` | bundled third-party plugins |
| `PLUGINS.lock`, `tools/update_plugins.sh` | pinned plugin repos and commits, plus a refresh script |
| `assets/logo.png` | the Mallard logo, as it is |
| `pragtical-ide-spec.md` | this file |

Rules:
- Custom code lives in new files. Upstream files are not edited, except small recorded points (branding, build).
- Upstream is merged on a regular basis and pushed to `master`.
- No Git UI or Git mappings in Quill. Git stays in the terminal.

## 8. What we write
1. `flash.lua`: `s`, type to search visible lines, press a label to jump, Esc cancels.
2. `kickstart_keys.lua`: the mappings in section 5.
3. `quill_ui.lua`: the UI redesign in section 9.
4. Fixes to the Vim plugin, starting with Space as leader.
5. Optional: Harpoon-style pinning.

## 9. UI redesign: Finder dark + neon cyberpunk
Dark theme only. macOS Finder layout, using the Taipei Neon colours (section 6).

| Finder part | In Quill |
|---|---|
| Sidebar | sections for Projects, Folders and Recent files, neon icons, dark panel |
| Top bar | back and forward, current path, project name, window controls |
| List view | rows with name, size, type and modified columns, plus a tab/buffer strip |
| Status bar | language, cursor position, LSP state, encoding, line count |
| Look | dark base `#090911`, neon accents, rounded panels, thin glow lines, soft glow edges |
| Logo | app icon and window icon from `assets/logo.png`, window title `Quill` |

Glow, gradients and fake glass are done in Lua with `renderer2d`. Real blur or a custom window frame needs C changes and comes later only if wanted.

## 10. Backend additions
Built for backend work, for the languages in section 4:

1. Terminal: Ghostty plugin, quick toggle key, split terminal. This replaces the Git UI.
2. Task runner: run `make`, `go test ./...`, `docker compose up`, migrations from one menu, output in a bottom panel.
3. REST/HTTP client: run `.http` request files from the editor (check plugin support first).
4. SQL: PostgreSQL highlighting, `sqlformatter`, `sqlfluff` lint.
5. Docker and YAML: `yaml-language-server` schemas for compose and Kubernetes, `hadolint` lint for Dockerfiles.
6. Go: `gopls`, `golangci-lint` diagnostics, `goimports` on save.
7. Python: `pyright` or `ruff` LSP, `ruff` format and lint.
8. Linters: `shellcheck`, `clang-tidy`, `yamllint`, `taplo` for TOML.
9. Run/debug: terminal debuggers (`dlv`, `pdb`, `lldb`) in the Ghostty panel. Check for a debug plugin before promising more.
10. Projects: recent projects list, project switcher, session restore.
11. Search: regex project search, exclude folders (`node_modules`, `vendor`), search only open files.
12. Snippets: Go table tests, Python pytest, error handling.
13. Comfort: format on save, trim trailing space, indent guides, bracket match, colour preview.
14. Branding: logo app icon, splash/dashboard screen, window title `Quill`.

## 11. Plan
| Phase | Work | Done when |
|---|---|---|
| 0 Setup | clone fork, install build deps, build, run on Ubuntu and NixOS, check theme and default-config hooks | a built Quill opens a file |
| 1 Base | bundle core plugins, theme, defaults, `PLUGINS.lock` | files open with highlighting and theme |
| 2 UI restyle | `quill_ui.lua`, logo icons, title `Quill`, splash | Finder dark neon layout works |
| 3 Languages and tools | LSPs, formatters, linters from sections 4 and 10, binary notes for Ubuntu and NixOS | completion, definition, format and lint work per section 4 |
| 4 Keys | leader support, section 5 mappings | daily editing without reaching for defaults |
| 5 Flash | `flash.lua` | jumps work with tabs and Unicode |
| 6 WakaTime | test, patch if needed | time appears on the dashboard |
| 7 Trial | use on a real project, log gaps | gap list decides next work |

Each phase is split into steps. Each step gets one commit, pushed to `master`.

Plugin source list (for `PLUGINS.lock`):

```
lsp lintplus lsp_snippets formatter ghostty vim nerdicons indentguide autoinsert bracketmatch colorpreview editorconfig
lsp_python lsp_go lsp_zig lsp_c lsp_rust lsp_typescript lsp_bash lsp_yaml lsp_lua
language_go language_zig language_rust language_ts language_jsx language_tsx language_sh language_psql language_yaml language_toml language_containerfile language_env
```
