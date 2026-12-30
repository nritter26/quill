-- C++ syntax and warning linter for lint+.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local compiler = find_binary("c++") or find_binary("g++") or find_binary("clang++")
if not compiler then return end

lintplus.add("cpp") {
  filename = {
    "%.h$", "%.H$", "%.inl$", "%.cpp$", "%.cc$", "%.C$", "%.cxx$",
    "%.c++$", "%.hh$", "%.hxx$", "%.hpp$", "%.h++$", "%.cu$", "%.ino$",
  },
  procedure = {
    command = lintplus.args_command(
      {
        compiler,
        "-fsyntax-only",
        lintplus.args,
        lintplus.filename,
      },
      "cpp_args"
    ),
    interpreter = lintplus.interpreter {
      info = "(.+):(%d+):(%d+): note: (.+)",
      warning = "(.+):(%d+):(%d+): warning: (.+)",
      error = "(.+):(%d+):(%d+): error: (.+)",
    },
  },
}
