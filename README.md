# Quill

A light, mouse-friendly backend editor with Kickstart-style Neovim keys.

Quill is a fork of [Pragtical](https://github.com/pragtical/pragtical). It
ships its own theme, plugins, defaults and UI. Git stays in the terminal.

<img src="assets/logo.png" alt="Quill logo" width="220" height="220">

## What is in Quill

- **Theme:** Taipei Neon, a dark neon theme.
- **UI:** Finder-like dark window bar, tabs, sidebar and status bar.
- **Fonts:** OpenAI Sans for the UI and JetBrains Mono for code.
- **Languages:** highlighting, LSP servers and formatters for Python, Go, Zig,
  C, Rust, JS/TS, Bash, PostgreSQL SQL, YAML, TOML, Dockerfile, .env and Lua.
- **Keys:** Kickstart-style leader keys on Space, LSP `g` prefix keys, split
  focus keys and completion keys.
- **Flash:** press `s` in normal mode, type a query, press Enter, then a label
  to jump.
- **Time tracking:** WakaTime plugin, patched for Pragtical.
- **Fonts and icons:** bundled plugins for icons, indent guides, bracket match
  and color preview.

No Git UI is included.

## Build

Quill builds with Meson and Ninja. See [docs/quill-build.md](docs/quill-build.md)
for Ubuntu and NixOS steps.

Quick start:

```sh
meson setup build --wrap-mode=default -Dbuildtype=release
ninja -C build
ninja -C build install
```

Check the build:

```sh
pragtical --version
```

The output ends in `-jit`, for example `3.16.0-jit`.

## Backend tools

Language servers, formatters and linters come from `PATH`. See
[docs/quill-tools.md](docs/quill-tools.md) for install commands.

## Spec and plan

The spec, key map, palette and phase plan are in
[pragtical-ide-spec.md](pragtical-ide-spec.md).

## Bundled plugins

Third-party plugins are pinned in [PLUGINS.lock](PLUGINS.lock). Refresh them
with:

```sh
tools/update_plugins.sh          # use pinned commits
tools/update_plugins.sh --bump   # newest commits, rewrites the lock file
```

Local patches live in `tools/patches/`.

## Licenses

Quill is free software; you can redistribute it and/or modify it under the
terms of the MIT license. See [LICENSE](LICENSE) for details.

See the [licenses](licenses/licenses.md) directory for details on licenses used
by the required dependencies.
