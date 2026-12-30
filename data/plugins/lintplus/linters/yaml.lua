-- YAML linter for lint+ using yamllint, with a PyYAML fallback.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local yamllint = find_binary("yamllint")
local python3 = find_binary("python3")

if yamllint then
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
elseif python3 then
  require("plugins.lintplus.pycheck").add(
    "yaml", "yaml", { "%.yaml$", "%.yml$" }, python3, lintplus, "yaml_args"
  )
end
