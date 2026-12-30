# Quill backend tools

Quill uses language servers, formatters and linters from `PATH`.
If a binary is not on `PATH`, the bundled `lsp_*` plugin falls back to its
plugin-manager default path.

## Language servers

| Language | Server | Ubuntu install | NixOS package |
|---|---|---|---|
| Python | `pyright-langserver`, `ruff` | `pip install pyright ruff` (or `uv tool install`) | `pyright`, `ruff` |
| Go | `gopls` | `go install golang.org/x/tools/gopls@latest` | `gopls` |
| Zig | `zls` | `zig` toolchain / `zls` release | `zls` |
| C | `clangd` | `clangd` | `clang-tools` |
| Rust | `rust-analyzer` | `rustup component add rust-analyzer` | `rust-analyzer` |
| JS / TS | `typescript-language-server` | `npm install -g typescript typescript-language-server` | `typescript-language-server` |
| Bash | `bash-language-server` | `npm install -g bash-language-server` | `bash-language-server` |
| YAML | `yaml-language-server` | `npm install -g yaml-language-server` | `yaml-language-server` |
| TOML | `taplo` (manual) | `cargo install taplo-cli --features lsp` | `taplo` |
| Lua | `lua-language-server` | release archive, or `apt install lua-language-server` if available | `lua-language-server` |

> TOML has no bundled `lsp_toml` plugin. Use `taplo` format on save, or add a
> small plugin that registers `taplo lsp stdio` with the `lsp` plugin.

## Formatters

| Language | Formatter | Ubuntu | NixOS |
|---|---|---|---|
| Python | `ruff` | `pip install ruff` | `ruff` |
| Go | `gofmt` / `goimports` | comes with `go`; `go install golang.org/x/tools/cmd/goimports@latest` | `go`, `gotools` |
| Zig | `zig fmt` | comes with `zig` | `zig` |
| C | `clang-format` | `apt install clang-format` | `clang-tools` |
| Rust | `rustfmt` | `rustup component add rustfmt` | `rustfmt` |
| JS / TS / YAML | `prettier` | `npm install -g prettier` | `prettier` |
| Bash | `shfmt` | `apt install shfmt` | `shfmt` |
| SQL | `sqlformatter` | `npm install -g sql-formatter` | `sql-formatter` |
| Lua | `stylua` | `cargo install stylua` | `stylua` |

## Linters (lintplus)

Quill loads lint+ linters automatically when a file opens or saves. Each
language has a built-in fallback, and stronger tools on `PATH` are used
when they are installed.

| Language | Default linter | Optional tool |
|---|---|---|
| C / C++ | `cc` / `c++` `-fsyntax-only` | `clang-tidy` |
| Go | `gofmt -e` | `golangci-lint`, `gopls` diagnostics |
| Zig | `zig ast-check` | |
| Python | `ruff`, `flake8`, or `python3` syntax check | `ruff` |
| Bash | `shellcheck`, or `bash -n` | `shellcheck` |
| JavaScript | `node --check` | |
| JSON / TOML / YAML / SQL | Python fallbacks (`json`, `tomllib`, PyYAML, SQLite) | `yamllint`, `sqlfluff` |
| Lua | `luacheck`, or Python block checker | `luacheck` |
| Rust | `cargo clippy` JSON, or Python block checker | `cargo` + `clippy` |
| TypeScript / TSX / JSX / CSS / HTML / XML / env / Markdown | Python / `xmllint` fallbacks | |
| Containerfile | `hadolint`, or Python fallback | `hadolint` |

Install `shellcheck`, `luacheck`, `yamllint`, `sqlfluff`, `hadolint` and
`golangci-lint` on Ubuntu or NixOS to get the stronger checks.

## Terminal tools

- Terminal plugin (`ghostty`) is not bundled yet. It needs a native build
  (LuaJIT + SDL3). Use an external terminal for now.
- Debuggers run in a terminal: `dlv` (Go), `pdb` (Python), `lldb` (C/Rust).
- REST client and task runner plugins are not written yet. Track them in the
  spec backlog (section 10, items 2 and 3).

## Ubuntu one-liner (example)

```
sudo apt install golang-go rustup clangd clang-format clang-tidy shellcheck shfmt \
  nodejs npm python3-pip pipx golangci-lint hadolint
pipx install pyright ruff sqlfluff yamllint
npm install -g typescript typescript-language-server bash-language-server \
  yaml-language-server prettier sql-formatter
go install golang.org/x/tools/gopls@latest
go install golang.org/x/tools/cmd/goimports@latest
cargo install stylua taplo-cli
```

## NixOS (example shell)

```
nix-shell -p gopls zls clang-tools rust-analyzer pyright ruff \
  nodejs typescript-language-server bash-language-server yaml-language-server \
  lua-language-server stylua sql-formatter golangci-lint shellcheck sqlfluff \
  hadolint yamllint go gotools rustfmt shfmt prettier taplo
```

On NixOS, add the tools to `environment.systemPackages` in your configuration, for example:

```nix
environment.systemPackages = with pkgs; [
  gopls zls clang-tools rust-analyzer pyright ruff
  nodejs typescript-language-server bash-language-server yaml-language-server
  lua-language-server stylua sql-formatter golangci-lint shellcheck sqlfluff
  hadolint yamllint go gotools rustfmt shfmt prettier taplo
];
```
