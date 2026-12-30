-- SQL linter for lint+ using sqlfluff, with a SQLite syntax fallback.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local sqlfluff = find_binary("sqlfluff")
local python3 = find_binary("python3")

if sqlfluff then
  lintplus.add("sql") {
    filename = { "%.sql$", "%.psql$" },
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
elseif python3 then
  require("plugins.lintplus.pycheck").add(
    "sql", "sql", { "%.sql$", "%.psql$" }, python3, lintplus, "sql_args"
  )
end
