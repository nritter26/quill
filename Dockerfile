# syntax=docker/dockerfile:1

FROM ubuntu:26.04 AS build

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential \
      ca-certificates \
      cmake \
      curl \
      git \
      meson \
      ninja-build \
      pkg-config \
      libfreetype-dev \
      libharfbuzz-dev \
      libpng-dev \
      libpcre2-dev \
      libsdl3-dev \
      libsdl3-image-dev \
      libsqlite3-dev \
      libuchardet-dev \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .

RUN meson setup build --wrap-mode=default -Dbuildtype=release \
      -Dnet=false \
      -Dextra_colors=false \
      -Dextra_languages=false \
      -Dppm=false \
      -Drepl_history=false \
      -Dlutf8_jit=disabled \
      --prefix=/opt/quill \
 && ninja -C build \
 && ninja -C build install


FROM ubuntu:26.04 AS runtime

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      libfreetype6 \
      libharfbuzz0b \
      libpng16-16t64 \
      libpcre2-8-0 \
      libsdl3-0 \
      libsdl3-image0 \
      libsqlite3-0 \
      libuchardet0 \
      libvulkan1 \
      libgl1 \
      mesa-vulkan-drivers \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -s /bin/bash quill \
 && mkdir -p /workspace \
 && chown quill:quill /workspace

COPY --from=build /opt/quill /opt/quill

USER quill
WORKDIR /workspace
ENV PATH="/opt/quill/bin:${PATH}"
ENV HOME="/home/quill"

ENTRYPOINT ["/opt/quill/bin/pragtical"]
