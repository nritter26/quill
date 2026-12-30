-- TOML syntax linter for lint+.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local python3 = find_binary("python3")
if not python3 then return end

local parse_script = [[
import re
import sys
import tomllib

try:
    with open(sys.argv[1], "rb") as f:
        tomllib.load(f)
except Exception as exc:
    text = str(exc)
    match = re.search(r"line (\d+), column (\d+)", text)
    line = getattr(exc, "lineno", None) or (int(match.group(1)) if match else 1)
    column = getattr(exc, "colno", None) or (int(match.group(2)) if match else 1)
    message = text.split(" (at line")[0]
    print("%s:%d:%d: %s" % (sys.argv[1], line, column, message))
]]

lintplus.add("toml") {
  filename = { "%.toml$" },
  procedure = {
    command = lintplus.command {
      python3,
      "-c",
      parse_script,
      lintplus.filename,
    },
    interpreter = lintplus.interpreter {
      error = "(.+):(%d+):(%d+): (.+)",
    },
  },
}
