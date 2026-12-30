-- Containerfile linter for lint+ using hadolint, with a fallback checker.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local hadolint = find_binary("hadolint")
local python3 = find_binary("python3")

local filenames = {
  "[/\\]Dockerfile$", "^Dockerfile$",
  "[/\\]Containerfile$", "^Containerfile$",
  "%.[cC]ontainerfile$", "%.[dD]ockerfile$",
  "%.dockerfile$", "%.containerfile$",
}

if hadolint then
  lintplus.add("dockerfile") {
    filename = filenames,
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
elseif python3 then
  require("plugins.lintplus.pycheck").add(
    "dockerfile", "dockerfile", filenames, python3, lintplus, "dockerfile_args"
  )
end
