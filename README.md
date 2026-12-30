<p align="center">
  <img src="docs/Quill.png" alt="Quill logo" width="420">
</p>

# Quill

Quill is a light, mouse-friendly code editor for Linux. It is a fork of
[Pragtical](https://pragtical.dev) with its own logo, plugins, colours and
defaults.

- New Quill logo and app icon for Linux, Windows and macOS
- VS Code Dark+-style dark UI with a Taipei Neon syntax palette
- Native system title bar, flat tabs, sidebar and blue status bar
- JetBrains Mono Nerd Font and Papirus file icons
- Kickstart-style keys with `Space` as leader, plus Vim mode
- LSP hover on `K` in Vim normal mode
- Bundled LSP, formatters, lint+, snippets, flash jump and language support
- Automatic lint+ checks on open and save with red error rows
- Built-in fallback linters for all bundled languages, with stronger tools
  from `PATH` when available
- X11 and Wayland support
- Git stays in the terminal

See [pragtical-ide-spec.md](pragtical-ide-spec.md) for the full spec and plan.

## Lightweight release

The Ubuntu installer, Docker image and Nix package build a lightweight
release. They turn off the optional network API, extra colour and language
packs, the plugin manager and REPL history. Quill keeps the bundled language
plugins, Taipei Neon theme, LSP support and linters. See
[docs/quill-build.md](docs/quill-build.md) for the exact build options.

## Install on Ubuntu

Ubuntu 26.04 or newer. This downloads the source archive, builds Quill and
installs it without cloning the repository:

```sh
curl -fsSL https://raw.githubusercontent.com/nritter26/quill/master/tools/install-ubuntu.sh | bash
quill file.txt
```

The script installs the build packages with `apt-get` when needed, builds the
lightweight release, then installs Quill to `~/.local/quill` with the `quill`
command in `~/.local/bin`, plus a desktop entry and icon. Add `~/.local/bin` to
`PATH` if it is not there already.

Options:

- `--no-deps` skips the `apt-get` step.
- `QUILL_PREFIX`, `QUILL_BIN_DIR`, `QUILL_REF` and `QUILL_TARBALL_URL` override
  the defaults.

Quill keeps user settings in `~/.config/pragtical`.

## Install on NixOS

Add Quill to your flake configuration:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    quill.url = "github:nritter26/quill";
  };

  outputs = { self, nixpkgs, quill, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        quill.nixosModules.default
        { programs.quill.enable = true; }
      ];
    };
  };
}
```

Then run `sudo nixos-rebuild switch`. This installs `quill`, its desktop entry
and its icon. The Nix package uses system libraries and the same lightweight
options as the Ubuntu installer.

You can also add the package without the module:

```nix
environment.systemPackages = [ inputs.quill.packages.${pkgs.stdenv.hostPlatform.system}.default ];
```

Or try it without a system install:

```sh
nix run github:nritter26/quill -- file.txt
nix profile install github:nritter26/quill
```

## Run from the container image (GHCR)

Every push to `master` builds the `Dockerfile` with GitHub Actions and publishes
`ghcr.io/nritter26/quill:latest` (plus a commit tag). CI uses the built-in
`GITHUB_TOKEN`, so no personal token is needed for CI publishing.

Install a `quill` command that runs the container image (Docker must be
installed):

```sh
curl -fsSL https://raw.githubusercontent.com/nritter26/quill/master/tools/install-container.sh | bash
quill file.txt
```

The launcher forwards X11 or Wayland sockets and mounts your Quill config
directory into the container.

Or run the image directly (X11 example):

```sh
docker run --rm -it -u "$(id -u):$(id -g)" -e HOME=/tmp/quill-home \
  -e DISPLAY="$DISPLAY" -e XAUTHORITY=/tmp/xauth \
  -v /tmp/.X11-unix:/tmp/.X11-unix:ro \
  -v "${XAUTHORITY:-$HOME/.Xauthority}:/tmp/xauth:ro" \
  -v "$HOME/.config/pragtical:/tmp/quill-home/.config/pragtical" \
  -v "$PWD:/workspace" -w /workspace \
  ghcr.io/nritter26/quill:latest file.txt
```

The image is public. If your Docker client is logged in to an account without
access, run `docker login ghcr.io`, or open the package in GitHub
(Packages -> `quill` -> Package settings) and set the visibility to public.

To build the image locally from a clone:

```sh
docker build -t ghcr.io/nritter26/quill:latest .
tools/install-container.sh --build
```

To publish from your machine instead of CI, put a token with `write:packages`
in `.env` (copy `.env.example`; `.env` is ignored by git):

```sh
cp .env.example .env    # set GHCR_TOKEN in .env
tools/publish-ghcr.sh
```

## Build from source

See [docs/quill-build.md](docs/quill-build.md) for Ubuntu, NixOS shell and
dependency notes.

## Backend tools

Language servers, formatters and linters come from `PATH`. Quill runs
bundled lint+ linters automatically on open and save, with the tools in
`PATH` used when available. See [docs/quill-tools.md](docs/quill-tools.md)
for install commands.
