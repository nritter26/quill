local style = require "core.style"
local common = require "core.common"

local function c(h) return { common.color(h) } end

-- UI colors: VS Code Dark+ style chrome.
style.background  = c "#1e1e1e"
style.background2 = c "#252526"
style.background3 = c "#2d2d30"
style.text        = c "#cccccc"
style.caret       = c "#2EF2E2"
style.accent      = c "#007acc"
style.dim         = c "#858585"
style.divider     = c "#2b2b2b"
style.selection   = c "#094771"
style.line_highlight = c "#2a2d2e"
style.line_number = c "#6e7681"
style.line_number2 = c "#cccccc"

style.scrollbar       = c "#424242"
style.scrollbar2      = c "#4f4f4f"
style.scrollbar_track = c "#1e1e1e"

style.good     = c "#89d185"
style.warn     = c "#cca700"
style.error    = c "#f14c4c"
style.modified = c "#e2c08d"

style.nagbar      = c "#c72e0f"
style.nagbar_text = c "#ffffff"
style.nagbar_dim  = { common.color "rgba(30, 30, 30, 0.60)" }

style.drag_overlay     = { common.color "rgba(0, 122, 204, 0.15)" }
style.drag_overlay_tab = c "#007acc"

style.search_selection      = c "#094771"
style.search_selection_text = c "#ffffff"

style.diff_delete            = c "#FF5563"
style.diff_insert            = c "#4DF59B"
style.diff_modify            = c "#FFE45C"
style.diff_delete_background = { common.color "rgba(255, 85, 99, 0.25)" }
style.diff_insert_background = { common.color "rgba(77, 245, 155, 0.25)" }
style.diff_modify_background = { common.color "rgba(255, 228, 92, 0.25)" }
style.diff_delete_inline     = { common.color "rgba(255, 85, 99, 0.38)" }
style.diff_insert_inline     = { common.color "rgba(77, 245, 155, 0.38)" }

style.lint = {
  info    = c "#75beff",
  hint    = c "#89d185",
  warning = c "#cca700",
  error   = c "#f14c4c",
}

-- Syntax highlighting palette (kept unchanged).
local s = style.syntax
s.normal     = c "#E4E6FF"
s.symbol     = c "#E4E6FF"
s.comment    = c "#8582BC"
s.keyword    = c "#FF4FA3"
s.keyword2   = c "#2EF2E2"
s["function"] = c "#FFE45C"
s.string     = c "#4DF59B"
s.number     = c "#FF9A52"
s.literal    = c "#C58BFF"
s.operator   = c "#6FC3FF"

style.log["INFO"]  = { icon = "i", color = style.text }
style.log["WARN"]  = { icon = "!", color = style.warn }
style.log["ERROR"] = { icon = "!", color = style.error }

return style
