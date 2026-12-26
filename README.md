The output ends in `-jit`, for example `3.16.0-jit`.

## Run from the container image (GHCR)

Every push to `master` builds the `Dockerfile` with GitHub Actions and publishes
`ghcr.io/nritter26/quill:latest` (plus a commit tag). CI uses the built-in
`GITHUB_TOKEN`, so no personal token is needed for CI publishing.

Install a `quill` command from this repository (Docker must be installed):

```sh
curl -fsSL https://raw.githubusercontent.com/nritter26/quill/master/tools/install-container.sh | bash
quill file.txt
```

Or run the image directly:

```sh
docker run --rm -it -u "$(id -u):$(id -g)" -e HOME=/tmp/quill-home \
  -e DISPLAY="$DISPLAY" -e XAUTHORITY=/tmp/xauth \
  -v /tmp/.X11-unix:/tmp/.X11-unix:ro -v "$XAUTHORITY:/tmp/xauth:ro" \
  -v "$HOME/.config/pragtical:/tmp/quill-home/.config/pragtical" \
  -v "$PWD:/workspace" -w /workspace \
  ghcr.io/nritter26/quill:latest file.txt
```

The CI workflow publishes the image on every push to `master`. To pull the image,
you may need to log in first with `docker login ghcr.io`. Otherwise, open the
package in GitHub (Packages -> `quill` -> Package settings) and set the
visibility to public.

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

Note on GitHub tokens: local publishing needs a token with `write:packages`.
Put it in `.env` (about `.env.example`). CI publishing does not need a personal
token; it uses the repository `GITHUB_TOKEN`.

## Backend tools

Language servers, formatters and linters come from `PATH`. See
[docs/quill-tools.md](docs/quill-tools.md) for install commands.
