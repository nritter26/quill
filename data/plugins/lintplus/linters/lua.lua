-- Lua syntax fallback linter for lint+ when luacheck is unavailable.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local python3 = find_binary("python3")
if not python3 then return end

require("plugins.lintplus.pycheck").add(
  "lua", "lua", { "%.lua$", "%.rockspec$" }, python3, lintplus
)
