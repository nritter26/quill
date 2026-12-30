-- YAML linter for lint+ using yamllint.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local yamllint = find_binary("yamllint")
if not yamllint then return end

lintplus.add("yaml") {
  filename = { "%.yaml$", "%.yml$" },
  procedure = {
    command = lintplus.args_command(
      {
        yamllint,
        "-f",
        "parsable",
        lintplus.args,
        lintplus.filename,
      },
      "yaml_args"
    ),
    interpreter = lintplus.interpreter {
      warning = "(.+):(%d+):(%d+): %[warning%] (.+)",
      error = "(.+):(%d+):(%d+): %[error%] (.+)",
    },
  },
}
