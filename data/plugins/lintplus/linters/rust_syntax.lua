-- Rust syntax fallback linter for lint+ when cargo is unavailable.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local python3 = find_binary("python3")
if not python3 then return end

require("plugins.lintplus.pycheck").add(
  "rust_syntax", "rust", { "%.rs$" }, python3, lintplus
)
