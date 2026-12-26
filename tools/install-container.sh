#!/usr/bin/env bash
# Install a `quill` command that runs the Quill container image.
# Usage:
#   tools/install-container.sh            pull the GHCR image and install ~/.local/bin/quill
#   tools/install-container.sh --build    build the image from this checkout instead
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${QUILL_IMAGE:-ghcr.io/nritter26/quill:latest}"
BIN_DIR="${QUILL_BIN_DIR:-$HOME/.local/bin}"
BUILD=0
[ "${1:-}" = "--build" ] && BUILD=1

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required to run Quill from a container." >&2
  exit 1
fi

if [ "$BUILD" = 1 ]; then
  docker build -t "$IMAGE" "$ROOT"
else
  docker pull "$IMAGE"
fi

mkdir -p "$BIN_DIR" "${XDG_CONFIG_HOME:-$HOME/.config}/pragtical"
cat > "$BIN_DIR/quill" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
IMAGE="${QUILL_IMAGE:-ghcr.io/nritter26/quill:latest}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/pragtical"
mkdir -p "$CONFIG_DIR"

args=(run --rm -i)
if [ -t 0 ] && [ -t 1 ]; then args+=(-t); fi
args+=(-u "$(id -u):$(id -g)" -e HOME=/tmp/quill-home)
args+=(-v "$CONFIG_DIR:/tmp/quill-home/.config/pragtical")

if [ -n "${DISPLAY:-}" ]; then
  args+=(-e "DISPLAY=$DISPLAY")
  if [ -d /tmp/.X11-unix ]; then
    args+=(-v /tmp/.X11-unix:/tmp/.X11-unix:ro)
  fi
  if [ -n "${XAUTHORITY:-}" ] && [ -f "$XAUTHORITY" ]; then
    args+=(-e XAUTHORITY=/tmp/quill-xauthority -v "$XAUTHORITY:/tmp/quill-xauthority:ro")
  fi
fi

if [ -n "${WAYLAND_DISPLAY:-}" ] && [ -d "${XDG_RUNTIME_DIR:-}" ]; then
  sock="$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY"
  if [ -S "$sock" ]; then
    args+=(-e "WAYLAND_DISPLAY=$WAYLAND_DISPLAY" -e XDG_RUNTIME_DIR=/tmp/quill-runtime)
    args+=(-v "$sock:/tmp/quill-runtime/$WAYLAND_DISPLAY")
  fi
fi

if [ -n "${XDG_RUNTIME_DIR:-}" ] && [ -d "$XDG_RUNTIME_DIR" ]; then
  args+=(-v "$XDG_RUNTIME_DIR:/tmp/host-runtime")
fi

args+=(-v "$PWD:/workspace" -w /workspace)
exec docker "${args[@]}" "$IMAGE" "$@"
EOF
chmod +x "$BIN_DIR/quill"

echo "Installed $BIN_DIR/quill"
echo "Run: quill [file ...]"
