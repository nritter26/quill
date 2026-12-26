#!/usr/bin/env bash
# Refresh the bundled plugins in data/plugins and data/libraries from
# PLUGINS.lock. Use --bump to fetch the newest commit of each repo and
# rewrite the lock file.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCK="$ROOT/PLUGINS.lock"
SRC="${QUILL_PLUGIN_SRC:-/tmp/quill-plugins-src}"
BUMP=0
[ "${1:-}" = "--bump" ] && BUMP=1

mkdir -p "$SRC" "$ROOT/data/libraries"

copy_plugin() {
  # copy_plugin <src-dir> <repo> ...
  local src="$1" repo="$2"; shift 2
  case "$repo" in
    pragtical/lsp)
      rm -rf "$ROOT/data/plugins/lsp"
      cp -r "$src" "$ROOT/data/plugins/lsp"
      rm -rf "$ROOT/data/plugins/lsp/.git" "$ROOT/data/plugins/lsp/screenshots"
      patch -s -p1 -d "$ROOT" < "$ROOT/tools/patches/lsp-font-path.patch"
      ;;
    pragtical/lintplus)
      rm -rf "$ROOT/data/plugins/lintplus"
      cp -r "$src" "$ROOT/data/plugins/lintplus"
      rm -rf "$ROOT/data/plugins/lintplus/.git" "$ROOT/data/plugins/lintplus/screenshots"
      ;;
    pragtical/formatter)
      rm -rf "$ROOT/data/plugins/formatter"
      cp -r "$src" "$ROOT/data/plugins/formatter"
      rm -rf "$ROOT/data/plugins/formatter/.git"
      ;;
    pragtical/plugins)
      for n in nerdicons indentguide autoinsert bracketmatch colorpreview editorconfig \
        language_go language_rust language_zig language_ts language_jsx language_tsx \
        language_sh language_psql language_yaml language_toml language_env; do
        if [ -f "$src/plugins/$n.lua" ]; then
          cp "$src/plugins/$n.lua" "$ROOT/data/plugins/"
        elif [ -d "$src/plugins/$n" ]; then
          rm -rf "$ROOT/data/plugins/$n"
          cp -r "$src/plugins/$n" "$ROOT/data/plugins/$n"
        fi
      done
      cp "$src/plugins/font_symbols_nerdfont_mono_regular.lua" "$ROOT/data/libraries/"
      sed -i 's/\r$//' "$ROOT/data/plugins/nerdicons.lua"
      patch -s -p1 -d "$ROOT" < "$ROOT/tools/patches/nerdicons-font-path.patch"
      ;;
    pragtical/lsp-servers)
      cp "$src/libraries/"*.lua "$ROOT/data/libraries/"
      for n in python go zig c rust typescript bash yaml lua; do
        cp "$src/plugins/lsp_$n.lua" "$ROOT/data/plugins/"
      done
      ;;
    mini-lite/vim)
      mkdir -p "$ROOT/data/plugins/vim"
      cp "$src/init.lua" "$ROOT/data/plugins/vim/init.lua"
      ;;
    mini-lite/command-line)
      mkdir -p "$ROOT/data/plugins/command-line"
      cp "$src/init.lua" "$ROOT/data/plugins/command-line/init.lua"
      ;;
    vqns/lite-xl-snippets)
      cp "$src/snippets.lua" "$src/lsp_snippets.lua" "$ROOT/data/plugins/"
      ;;
    Akshatoff/lite-xl-wakatime)
      cp "$src/wakatime.lua" "$ROOT/data/plugins/wakatime.lua"
      patch -s -p1 -d "$ROOT" < "$ROOT/tools/patches/wakatime-pragtical.patch"
      ;;
    FilBot3/lite-xl-language-containerfile)
      cp "$src/init.lua" "$ROOT/data/plugins/language_containerfile.lua"
      ;;
    *)
      echo "No copy rule for $repo" >&2
      exit 1
      ;;
  esac
}

while IFS= read -r line || [ -n "$line" ]; do
  case "$line" in
    ''|\#*) echo "$line"; continue ;;
  esac
  read -r repo commit <<< "$line"
  name="$(echo "$repo" | tr '/' '_')"
  dir="$SRC/$name"
  if [ ! -d "$dir/.git" ]; then
    git clone -q --depth 1 "https://github.com/$repo" "$dir"
  fi
  if [ "$BUMP" = 1 ]; then
    git -C "$dir" fetch -q --depth 1 origin HEAD
    git -C "$dir" checkout -q FETCH_HEAD
    commit="$(git -C "$dir" rev-parse HEAD)"
  else
    if ! git -C "$dir" cat-file -e "$commit^{commit}" 2>/dev/null; then
      git -C "$dir" fetch -q --depth 1 origin "$commit"
    fi
    git -C "$dir" checkout -q "$commit"
  fi
  copy_plugin "$dir" "$repo"
  echo "$repo $commit"
done < "$LOCK" > "$LOCK.new"

if [ "$BUMP" = 1 ]; then
  mv "$LOCK.new" "$LOCK"
  git -C "$ROOT" diff --stat -- PLUGINS.lock data/plugins data/libraries
else
  rm -f "$LOCK.new"
fi

echo "Plugins synced from $SRC"
