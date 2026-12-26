local style = require "core.style"
local common = require "core.common"

local function c(h) return { common.color(h) } end

style.background  = c "#0B0A2B"
style.background2 = c "#07061F"
style.background3 = c "#17154A"
style.text        = c "#E4E6FF"
style.caret       = c "#2EF2E2"
style.accent      = c "#2EF2E2"
style.dim         = c "#8582BC"
style.divider     = c "#17154A"
style.selection   = c "#3A2470"
style.line_highlight = c "#17154A"
style.line_number = c "#4E4A8A"
style.line_number2 = c "#E4E6FF"

style.scrollbar       = c "#3A2470"
style.scrollbar2      = c "#FF4FA3"
style.scrollbar_track = c "#07061F"

style.good     = c "#4DF59B"
style.warn     = c "#FF9A52"
style.error    = c "#FF5563"
style.modified = c "#2EF2E2"

style.nagbar      = c "#FF4FA3"
style.nagbar_text = c "#E4E6FF"
style.nagbar_dim  = { common.color "rgba(11, 10, 43, 0.60)" }

style.drag_overlay     = { common.color "rgba(46, 242, 226, 0.12)" }
style.drag_overlay_tab = c "#FF4FA3"

style.search_selection      = c "#C58BFF"
style.search_selection_text = c "#0B0A2B"

style.diff_delete            = c "#FF5563"
style.diff_insert            = c "#4DF59B"
style.diff_modify            = c "#FFE45C"
style.diff_delete_background = { common.color "rgba(255, 85, 99, 0.25)" }
style.diff_insert_background = { common.color "rgba(77, 245, 155, 0.25)" }
style.diff_modify_background = { common.color "rgba(255, 228, 92, 0.25)" }
style.diff_delete_inline     = { common.color "rgba(255, 85, 99, 0.38)" }
style.diff_insert_inline     = { common.color "rgba(77, 245, 155, 0.38)" }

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
