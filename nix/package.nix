{ lib
, stdenv
, fetchzip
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

  widgets = fetchzip {
    url = "https://github.com/pragtical/widget/archive/4dd9aa22b4e5106b0dd0fe29155299af4958ecf9.tar.gz";
    hash = "sha256-D+A807W79ijueWWGhY5abmCfe5OUgaIifFQVZ2ksjHs=";
  };

  postPatch = ''
    mkdir -p subprojects/widget
    cp -r ${finalAttrs.widgets}/. subprojects/widget/
    cp subprojects/packagefiles/widget/meson.build subprojects/packagefiles/widget/meson_options.txt subprojects/widget/
  '';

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
    "-Drepl_history=false"
  ];

  meta = {
    description = "Light, mouse-friendly code editor with a VS Code Dark+ style UI";
    homepage = "https://github.com/nritter26/quill";
    license = lib.licenses.mit;
    mainProgram = "quill";
    platforms = lib.platforms.linux;
  };
})
