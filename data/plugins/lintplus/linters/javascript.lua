-- JavaScript syntax linter for lint+ using Node.

local lintplus = require "plugins.lintplus"
local find_binary = require "plugins.lintplus.findbin"

local node = find_binary("node")
if not node then return end

local states = {}

lintplus.add("javascript") {
  filename = { "%.js$", "%.cjs$", "%.mjs$" },
  procedure = {
    command = lintplus.args_command(
      {
        node,
        "--check",
        lintplus.args,
        lintplus.filename,
      },
      "javascript_args"
    ),
    interpreter = function(filename, line)
      local path, line_number = line:match("^(.-):(%d+)$")
      if path then
        states[filename] = {
          line_number = tonumber(line_number),
          path = path,
        }
        return function() return nil end
      end

      local state = states[filename]
      if state then
        if not state.column then
          local column = line:match("^%s*()%^")
          if column then state.column = column return function() return nil end end
        end
        local message = line:match("^SyntaxError: (.+)$")
          or line:match("^[%a_]+Error: (.+)$")
        if message then
          states[filename] = nil
          local emitted = false
          return function()
            if emitted then return nil end
            emitted = true
            return state.path or filename,
              state.line_number or 1,
              state.column or 1,
              "error",
              message
          end
        end
      end
      return function() return nil end
    end,
  },
}
