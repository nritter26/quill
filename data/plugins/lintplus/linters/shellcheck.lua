-- Shell linter for lint+ using shellcheck, with bash -n as a syntax fallback.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local shellcheck = find_binary("shellcheck")
local bash = find_binary("bash")
if not (shellcheck or bash) then return end

local command, interpreter
if shellcheck then
  command = lintplus.args_command(
    {
      shellcheck,
      "--format=gcc",
      lintplus.args,
      lintplus.filename,
    },
    "shellcheck_args"
  )
  interpreter = lintplus.interpreter {
    info = "(.*):(%d+):(%d+): note: (.+)",
    error = "(.*):(%d+):(%d+): error: (.+)",
    warning = "(.*):(%d+):(%d+): warning: (.+)",
  }
else
  command = lintplus.args_command(
    {
      bash,
      "-n",
      lintplus.args,
      lintplus.filename,
    },
    "bash_args"
  )
  interpreter = function(filename, line)
    local emitted = false
    return function()
      if emitted then return nil end
      local line_number, message = line:match("^.-: line (%d+): (.+)$")
      if not line_number then return nil end
      emitted = true
      return filename, tonumber(line_number), 1, "error", message
    end
  end
end

lintplus.add("shellcheck") {
  filename = { "%.sh$", "%.bash$", "%.zsh$", "APKBUILD$", "PKGBUILD$" },
  syntax = {
    "Shell script",
    "shellscript",
    "bashscript",
    "Bash script",
    "Bash",
    "bash",
  },
  procedure = {
    command = command,
    interpreter = interpreter,
  },
}
