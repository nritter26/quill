#!/usr/bin/env bash
# Build the Quill container image and push it to GHCR.
# Reads GHCR_TOKEN (or GITHUB_TOKEN) from the environment or from .env.
# Use --build-only to build the image locally without pushing.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ -f "$ROOT/.env" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$ROOT/.env"
  set +a
fi

OWNER="${GHCR_OWNER:-nritter26}"
IMAGE="${GHCR_IMAGE:-quill}"
USER_NAME="${GHCR_USER:-$OWNER}"
TAG="$(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo local)"
REF="ghcr.io/$OWNER/$IMAGE"
BUILD_ONLY=0
[ "${1:-}" = "--build-only" ] && BUILD_ONLY=1

if [ "$BUILD_ONLY" = 0 ]; then
  TOKEN="${GHCR_TOKEN:-${GITHUB_TOKEN:-}}"
  if [ -z "$TOKEN" ]; then
    echo "GHCR_TOKEN is not set. Put it in .env (see .env.example), or let the GitHub Actions workflow publish on push." >&2
    exit 1
  fi
  printf '%s' "$TOKEN" | docker login ghcr.io -u "$USER_NAME" --password-stdin >/dev/null
fi

BUILD_ARGS=(buildx build --platform linux/amd64 -t "$REF:latest" -t "$REF:$TAG")
if [ "$BUILD_ONLY" = 0 ]; then
  BUILD_ARGS+=(--push)
else
  BUILD_ARGS+=(--load)
fi
BUILD_ARGS+=("$ROOT")

docker "${BUILD_ARGS[@]}"
echo "Image: $REF:latest ($REF:$TAG)"
