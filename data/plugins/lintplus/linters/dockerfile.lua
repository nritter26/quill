-- Dockerfile linter for lint+ using hadolint.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local hadolint = find_binary("hadolint")
if not hadolint then return end

lintplus.add("dockerfile") {
  filename = {
    "^Dockerfile$", "^Containerfile$",
    "%.Dockerfile$", "%.Containerfile$",
    "%.dockerfile$", "%.containerfile$",
  },
  procedure = {
    command = lintplus.args_command(
      {
        hadolint,
        "--format",
        "gcc",
        lintplus.args,
        lintplus.filename,
      },
      "dockerfile_args"
    ),
    interpreter = function(filename, line)
      local emitted = false
      return function()
        if emitted then return nil end
        local file, line_number, column, rest = line:match(
          "^(.-):(%d+):(%d+): (.+)$"
        )
        if not file then return nil end
        emitted = true
        local kind = "warning"
        local level, message = rest:match("^(%a+): (.+)$")
        if level == "error" or level == "warning" or level == "info"
          or level == "style"
        then
          kind = level == "style" and "info" or level
          rest = message
        end
        return file, tonumber(line_number), tonumber(column), kind, rest
      end
    end,
  },
}
