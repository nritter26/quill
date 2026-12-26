-- mod-version:3
-- Module: quill_defaults
-- Description: Quill defaults: theme and editor settings.
-- Settings in USERDIR/init.lua load first, so users can override these.

local core = require "core"
local config = require "core.config"

-- Theme
core.reload_module("colors.taipei_neon")

-- Editor
config.highlight_current_line = "no_selection"
config.draw_whitespace = true
config.indent_size = 2
config.tab_close_button = true
config.always_show_tabs = true
config.max_visited_files = 50
config.inline_messages = true

-- Comfort
config.plugins.trimwhitespace = config.plugins.trimwhitespace or {}
config.plugins.trimwhitespace.enabled = true

-- Shared namespace for the other Quill plugins.
core.quill = core.quill or {}
core.quill.theme = "taipei_neon"
