-- XML linter for lint+ using xmllint, with an Expat fallback.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local xmllint = find_binary("xmllint")
local python3 = find_binary("python3")
local filenames = { "%.xml$", "%.svg$" }

if xmllint then
  lintplus.add("xml") {
    filename = filenames,
    procedure = {
      command = lintplus.args_command(
        {
          xmllint,
          "--noout",
          lintplus.args,
          lintplus.filename,
        },
        "xml_args"
      ),
      interpreter = function(filename, line)
        local emitted = false
        return function()
          if emitted then return nil end
          local file, line_number, message = line:match(
            "^(.-):(%d+): parser error : (.+)$"
          )
          if not file then return nil end
          emitted = true
          return file, tonumber(line_number), 1, "error", message
        end
      end,
    },
  }
elseif python3 then
  require("plugins.lintplus.pycheck").add(
    "xml", "xml", filenames, python3, lintplus, "xml_args"
  )
end
