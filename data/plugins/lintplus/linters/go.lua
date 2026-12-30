-- Go syntax linter for lint+ using gofmt.
-- golangci-lint and gopls provide deeper checks when installed.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local gofmt = find_binary("gofmt")
if not gofmt then return end

lintplus.add("go") {
  filename = { "%.go$" },
  procedure = {
    command = lintplus.args_command(
      {
        gofmt,
        "-e",
        "-l",
        lintplus.args,
        lintplus.filename,
      },
      "go_args"
    ),
    interpreter = lintplus.interpreter {
      error = "(.+):(%d+):(%d+): (.+)",
    },
  },
}
