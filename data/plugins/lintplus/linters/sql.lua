-- SQL linter for lint+ using sqlfluff.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local sqlfluff = find_binary("sqlfluff")
if not sqlfluff then return end

lintplus.add("sql") {
  filename = { "%.sql$" },
  procedure = {
    command = lintplus.args_command(
      {
        sqlfluff,
        "lint",
        "--format",
        "unix",
        "--nocolor",
        lintplus.args,
        lintplus.filename,
      },
      "sql_args"
    ),
    interpreter = lintplus.interpreter {
      warning = "(.+):(%d+):(%d+): (.+)",
    },
  },
}
