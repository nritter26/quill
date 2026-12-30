#!/usr/bin/env bash
# Install Quill on Ubuntu (26.04 or newer) without cloning the repository.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/nritter26/quill/master/tools/install-ubuntu.sh | bash
#
# Options:
#   --no-deps    Do not install system build packages with apt-get
#
# Environment:
#   QUILL_REF          Git branch, tag or commit to install (default: master)
#   QUILL_TARBALL_URL  Override the source archive URL
#   QUILL_PREFIX       Install prefix (default: ~/.local/quill)
#   QUILL_BIN_DIR      Directory for the quill command (default: ~/.local/bin)
set -euo pipefail

REPO="${QUILL_REPO:-nritter26/quill}"
REF="${QUILL_REF:-master}"
PREFIX="${QUILL_PREFIX:-$HOME/.local/quill}"
BIN_DIR="${QUILL_BIN_DIR:-$HOME/.local/bin}"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
TARBALL_URL="${QUILL_TARBALL_URL:-https://github.com/$REPO/archive/${REF}.tar.gz}"
NO_DEPS=0

for arg in "$@"; do
  case "$arg" in
    --no-deps) NO_DEPS=1 ;;
    -h|--help)
      sed -n '2,14p' "$0" 2>/dev/null || true
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

DEPS=(
  build-essential
  ca-certificates
  cmake
  curl
  git
  meson
  ninja-build
  pkg-config
  libfreetype-dev
  libharfbuzz-dev
  libpng-dev
  libpcre2-dev
  libsdl3-dev
  libsdl3-image-dev
  libsqlite3-dev
  libuchardet-dev
)

if [ "$NO_DEPS" = 0 ]; then
  if ! command -v apt-get >/dev/null 2>&1; then
    echo "apt-get is required. Run this script on Ubuntu or Debian, or use --no-deps." >&2
    exit 1
  fi
  missing=0
  for pkg in "${DEPS[@]}"; do
    if ! dpkg -s "$pkg" >/dev/null 2>&1; then
      missing=1
      break
    fi
  done
  if [ "$missing" = 1 ]; then
    SUDO=""
    if [ "$(id -u)" -ne 0 ]; then
      SUDO="sudo"
    fi
    $SUDO apt-get update
    $SUDO apt-get install -y --no-install-recommends "${DEPS[@]}"
  fi
fi

for cmd in meson ninja pkg-config curl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 1
  fi
done

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Quill ($REF)..."
curl -fsSL "$TARBALL_URL" -o "$TMP/quill.tar.gz"
tar -xzf "$TMP/quill.tar.gz" -C "$TMP"
SRC="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
if [ -z "$SRC" ] || [ ! -f "$SRC/meson.build" ]; then
  echo "The downloaded archive does not contain a Quill source tree." >&2
  exit 1
fi

echo "Building Quill..."
meson setup "$TMP/build" "$SRC" \
  --wrap-mode=default \
  -Dbuildtype=release \
  -Dnet=false \
  -Dextra_colors=false \
  -Dextra_languages=false \
  -Dppm=false \
  -Drepl_history=false \
  -Dlutf8_jit=disabled \
  --prefix="$PREFIX"
ninja -C "$TMP/build"
meson install -C "$TMP/build"

if [ ! -x "$PREFIX/bin/pragtical" ]; then
  echo "Build finished but $PREFIX/bin/pragtical was not installed." >&2
  exit 1
fi

mkdir -p "$BIN_DIR"
cat > "$BIN_DIR/quill" <<EOF
#!/usr/bin/env bash
exec "$PREFIX/bin/pragtical" "\$@"
EOF
chmod +x "$BIN_DIR/quill"

# User-local launcher entry and icon.
mkdir -p "$DATA_DIR/applications" "$DATA_DIR/icons/hicolor/256x256/apps"
if [ -f "$PREFIX/share/applications/dev.nritter26.Quill.desktop" ]; then
  sed "s|^Exec=quill |Exec=$PREFIX/bin/pragtical |" \
    "$PREFIX/share/applications/dev.nritter26.Quill.desktop" \
    > "$DATA_DIR/applications/dev.nritter26.Quill.desktop"
fi
if [ -f "$PREFIX/share/icons/hicolor/256x256/apps/quill.png" ]; then
  cp "$PREFIX/share/icons/hicolor/256x256/apps/quill.png" \
    "$DATA_DIR/icons/hicolor/256x256/apps/quill.png"
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$DATA_DIR/applications" >/dev/null 2>&1 || true
fi

VERSION="$("$BIN_DIR/quill" --version 2>/dev/null | head -n 1 || true)"
echo "Installed Quill to $PREFIX${VERSION:+ ($VERSION)}"
echo "Command: $BIN_DIR/quill"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Add $BIN_DIR to PATH: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
