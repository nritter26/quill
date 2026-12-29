#include "renderer/backend.h"
#include "renderer/backend/sdlgpu.h"
#include "renderer/backend/sdlrenderer.h"
#include "renderer/backend/surface.h"
#include <stdio.h>

static const RenBackend *current_backend = NULL;

#ifndef PRAGTICAL_DEFAULT_RENDERER_BACKEND
#define PRAGTICAL_DEFAULT_RENDERER_BACKEND "surface"
#endif

const char *renbackend_default_name(void) {
  return PRAGTICAL_DEFAULT_RENDERER_BACKEND;
}

static const RenBackend *renbackend_from_name(const char *name) {
  if (!name || name[0] == '\0')
    return NULL;
  if (SDL_strcmp(name, "surface") == 0)
    return renbackend_surface();
  if (SDL_strcmp(name, "sdlrenderer") == 0)
    return renbackend_sdlrenderer();
  if (SDL_strcmp(name, "sdlgpu") == 0)
    return renbackend_sdlgpu();
  return NULL;
}

static bool video_driver_is_wayland(void) {
  const char *driver = SDL_GetCurrentVideoDriver();
  return driver && SDL_strcmp(driver, "wayland") == 0;
}

bool renbackend_select(const char *name) {
  const RenBackend *backend = renbackend_from_name(name);
  if (!backend)
    return false;
  current_backend = backend;
  return true;
}

bool renbackend_available(const RenBackend *backend) {
  if (!backend)
    return false;
  if (backend->available && !backend->available())
    return false;
  return true;
}

void renbackend_prepare_window(void) {
  const char *requested = SDL_getenv("PRAGTICAL_RENDERER");
  if (requested && requested[0] != '\0')
    return;
  if (SDL_strcmp(renbackend_default_name(), "surface") == 0 &&
      video_driver_is_wayland()) {
    renbackend_select("sdlrenderer");
  }
}

const RenBackend *renbackend_current(void) {
  if (!current_backend) {
    const char *requested = SDL_getenv("PRAGTICAL_RENDERER");
    const char *name = requested;
    if (!name || name[0] == '\0') {
      name = renbackend_default_name();
      /* The surface backend has no window framebuffer on Wayland. */
      if (SDL_strcmp(name, "surface") == 0 && video_driver_is_wayland())
        name = "sdlrenderer";
    }
    current_backend = renbackend_from_name(name);
    if (!current_backend) {
      fprintf(stderr,
        "Unknown PRAGTICAL_RENDERER value '%s'; falling back to '%s'\n",
        name,
        renbackend_default_name()
      );
      current_backend = renbackend_from_name(renbackend_default_name());
    }
    /* If the selected backend can't initialize (e.g. no usable GPU device),
    ** fall back to another backend instead of aborting the process. */
    if (current_backend && !renbackend_available(current_backend)) {
      fprintf(stderr,
        "Renderer backend '%s' is unavailable; falling back to '%s'\n",
        current_backend->name,
        video_driver_is_wayland() ? "sdlrenderer" : "surface"
      );
      const char *fallback = video_driver_is_wayland() ? "sdlrenderer" : "surface";
      const RenBackend *next = renbackend_from_name(fallback);
      if (!next || next == current_backend || !renbackend_available(next))
        next = video_driver_is_wayland() ? renbackend_sdlgpu() : renbackend_sdlrenderer();
      if (!next || !renbackend_available(next))
        next = renbackend_surface();
      current_backend = next;
    }
    if (!current_backend)
      current_backend = renbackend_surface();
  }
  return current_backend;
}
