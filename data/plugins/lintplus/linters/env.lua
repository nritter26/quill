-- Environment file fallback linter for lint+.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local python3 = find_binary("python3")
if not python3 then return end

require("plugins.lintplus.pycheck").add(
  "env",
  "env",
  { "%.env$", "[/\\]%.env%.[%w_.%-]+$", "^%.env%.[%w_.%-]+$" },
  python3,
  lintplus
)
