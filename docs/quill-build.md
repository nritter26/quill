# Building Quill

Quill is a fork of Pragtical. Build it with Meson and Ninja.

## Install without a clone

For normal use, do not build manually:

- Ubuntu: run `tools/install-ubuntu.sh` (see the README for the one-liner).
- NixOS: use the flake input and `programs.quill.enable` (see the README).

The notes below are for development builds.

## Ubuntu

Install the build tools and development packages (Ubuntu 26.04 or newer):

```
sudo apt install build-essential meson ninja-build pkg-config git cmake curl \
  libsdl3-dev libsdl3-image-dev libfreetype-dev libharfbuzz-dev libpng-dev \
  libpcre2-dev libuchardet-dev libsqlite3-dev
```

Configure, build and install:

```
meson setup build --wrap-mode=default -Dbuildtype=release
ninja -C build
ninja -C build install
```

The install prefix defaults to `/usr/local`. Use `--prefix "$HOME/.local/quill"`
to install in your home folder.

The `--wrap-mode=default` flag lets Meson use system libraries first and
download a bundled copy only when a library is missing. `git` is needed for the
bundled wraps.

The Ubuntu installer, the Dockerfile and the Nix package build a lighter
release with these options:

```
-Dnet=false -Dextra_colors=false -Dextra_languages=false \
  -Dppm=false -Drepl_history=false -Dlutf8_jit=disabled
```

Add them to a development build if you want the same setup. The bundled
language plugins, Taipei Neon colours and lint+ linters stay installed.

## NixOS

The repository has a `flake.nix` with a package and a NixOS module. Build or run
it directly:

```
nix build github:nritter26/quill
./result/bin/quill --version
nix run github:nritter26/quill -- file.txt
```

The package uses system libraries from nixpkgs and disables the optional network
API, REPL history, plugin manager and extra language/colour wraps so the build
stays offline.

## Build without root (used for the first build)

If you cannot install system packages, build SDL3 once into a local prefix,
then point Meson at it:

```
cmake -S subprojects/sdl3 -B /tmp/sdl3-build -DCMAKE_INSTALL_PREFIX="$HOME/.local/quill-deps" \
  -DSDL_STATIC=ON -DSDL_SHARED=OFF -DSDL_STATIC_PIC=ON \
  -DSDL_X11=ON -DSDL_X11_XCURSOR=OFF -DSDL_X11_XRANDR=OFF -DSDL_X11_XINPUT=OFF \
  -DSDL_X11_XFIXES=OFF -DSDL_X11_XTEST=OFF -DSDL_X11_XINERAMA=OFF -DSDL_X11_XSCRNSAVER=OFF \
  -DSDL_X11_XSHAPE=OFF -DSDL_X11_XVM=OFF -DSDL_WAYLAND=OFF -DSDL_DBUS=OFF -DSDL_IBUS=OFF \
  -DSDL_PIPEWIRE=OFF -DSDL_AUDIO=OFF -DSDL_GPU=OFF -DSDL_VULKAN=OFF -DSDL_OPENGL=OFF \
  -DSDL_OPENGLES=OFF -DSDL_LIBUDEV=OFF -DSDL_TESTS=OFF -DSDL_EXAMPLES=OFF \
  -DSDL_CAMERA=OFF -DSDL_JOYSTICK=OFF -DSDL_HAPTIC=OFF -DSDL_HIDAPI=OFF \
  -DSDL_POWER=OFF -DSDL_SENSOR=OFF
cmake --build /tmp/sdl3-build -j"$(nproc)"
cmake --install /tmp/sdl3-build

PKG_CONFIG_PATH="$HOME/.local/quill-deps/lib/pkgconfig" \
  meson setup build --wrap-mode=default -Dbuildtype=release -Dnet=false
ninja -C build
```

This SDL3 build has X11 only (no Wayland), so start Quill with
`SDL_VIDEODRIVER=x11`. With the system `libsdl3-dev` package, Wayland and
X11 both work.

## Check the build

```
bin/pragtical --version
```

Expected output: a version string ending in `-jit`, for example
`3.16.0-jit`. Installed builds also provide a `quill` symlink.
