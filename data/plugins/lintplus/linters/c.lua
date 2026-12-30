-- C syntax and warning linter for lint+.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local compiler = find_binary("cc") or find_binary("gcc") or find_binary("clang")
if not compiler then return end

lintplus.add("c") {
  filename = { "%.c$" },
  procedure = {
    command = lintplus.args_command(
      {
        compiler,
        "-fsyntax-only",
        lintplus.args,
        lintplus.filename,
      },
      "c_args"
    ),
    interpreter = lintplus.interpreter {
      info = "(.+):(%d+):(%d+): note: (.+)",
      warning = "(.+):(%d+):(%d+): warning: (.+)",
      error = "(.+):(%d+):(%d+): error: (.+)",
    },
  },
}
