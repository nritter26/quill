-- mod-version:3
-- Module: quill_defaults
-- Description: Quill defaults: theme and editor settings.
-- Settings in USERDIR/init.lua load first, so users can override these.

local core = require "core"
local common = require "core.common"
local config = require "core.config"
local style = require "core.style"
local renderer = require "renderer"

-- Theme
core.reload_module("colors.taipei_neon")

-- Native system title bar and window controls are the default.

-- App and code font: JetBrains Mono Nerd Font.
local font_path = DATADIR .. "/fonts/JetBrainsMonoNerdFont-Regular.ttf"
if system.get_file_info(font_path) then
  local font_opts = { antialiasing = "grayscale", hinting = "slight" }
  style.font = renderer.font.load(font_path, 14 * SCALE, font_opts)
  style.big_font = style.font:copy(40 * SCALE)
  style.code_font = renderer.font.load(font_path, 14 * SCALE, font_opts)
end

-- Compact VS Code-like spacing.
style.padding = {
  x = common.round(10 * SCALE),
  y = common.round(6 * SCALE),
}
style.tab_width = common.round(180 * SCALE)

-- Editor
config.highlight_current_line = "no_selection"
config.draw_whitespace = true
config.indent_size = 2
config.tab_close_button = true
config.always_show_tabs = true
config.max_visited_files = 50
config.inline_messages = true

-- Shared namespace for the other Quill plugins.
core.quill = core.quill or {}
core.quill.theme = "taipei_neon"
