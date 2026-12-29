{ lib
, stdenv
, meson
, ninja
, pkg-config
, luajit
, sdl3
, sdl3-image
, sdl3-mixer
, freetype
, harfbuzz
, libpng
, pcre2
, libuchardet
, sqlite
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "quill";
  version = "3.16.0";

  src = lib.cleanSource ./..;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    luajit
    sdl3
    sdl3-image
    sdl3-mixer
    freetype
    harfbuzz
    libpng
    pcre2
    libuchardet
    sqlite
  ];

  mesonFlags = [
    "-Duse_system_lua=true"
    "-Dnet=false"
    "-Dlutf8_jit=disabled"
    "-Dextra_colors=false"
    "-Dextra_languages=false"
    "-Dppm=false"
  ];

  meta = {
    description = "Light code editor with a dark neon Finder-style UI";
    homepage = "https://github.com/nritter26/quill";
    license = lib.licenses.mit;
    mainProgram = "quill";
    platforms = lib.platforms.linux;
  };
})
