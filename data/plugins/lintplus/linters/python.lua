-- Python linter for lint+.
-- Uses ruff when available, then flake8, then the Python compiler for syntax checks.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local ruff = find_binary("ruff")
local flake8 = find_binary("flake8")
local python3 = find_binary("python3")

if not (ruff or flake8 or python3) then return end

local parse_script = [[
import sys

try:
    compile(open(sys.argv[1], "rb").read(), sys.argv[1], "exec")
except SyntaxError as exc:
    print("%s:%d:%d: %s" % (sys.argv[1], exc.lineno or 1, exc.offset or 1, exc.msg))
]]

local function parse_diagnostic(line, default_kind)
  local file, line_number, column, message = line:match(
    "^(.-):(%d+):(%d+): (.+)$"
  )
  if not file then return nil end
  local kind = default_kind
  local code = message:match("^([A-Z]+%d+)")
  if code and code:match("^E9%d%d") then
    kind = "error"
  elseif message:lower():find("syntaxerror", 1, true)
    or message:lower():find("invalid syntax", 1, true)
  then
    kind = "error"
  end
  return file, tonumber(line_number), tonumber(column), kind, message
end

local function diagnostic_interpreter(default_kind)
  return function(filename, line)
    local emitted = false
    return function()
      if emitted then return nil end
      local file, line_number, column, kind, message =
        parse_diagnostic(line, default_kind)
      if not file then return nil end
      emitted = true
      return file or filename, line_number, column, kind, message
    end
  end
end

local command, interpreter
if ruff then
  command = lintplus.args_command(
    {
      ruff,
      "check",
      "--no-cache",
      "--output-format",
      "concise",
      lintplus.args,
      lintplus.filename,
    },
    "python_args"
  )
  interpreter = diagnostic_interpreter("warning")
elseif flake8 then
  command = lintplus.args_command(
    {
      flake8,
      lintplus.args,
      lintplus.filename,
    },
    "flake8_args"
  )
  interpreter = diagnostic_interpreter("warning")
else
  command = lintplus.args_command(
    {
      python3,
      "-c",
      parse_script,
      lintplus.args,
      lintplus.filename,
    },
    "python_args"
  )
  interpreter = diagnostic_interpreter("error")
end

lintplus.add("python") {
  filename = "%.py$",
  procedure = {
    command = command,
    interpreter = interpreter,
  },
}
