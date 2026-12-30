-- Register a lint+ linter backed by the bundled Python fallback checkers.

local M = {}

local source = debug.getinfo(1, "S").source
local directory = source:match("^@(.*)[/\\][^/\\]*$") or "."
M.script = directory .. PATHSEP .. "linters" .. PATHSEP .. "quill_check.py"

function M.add(name, mode, filenames, python3, lintplus, config_key)
  lintplus.add(name) {
    filename = filenames,
    procedure = {
      command = lintplus.args_command(
        {
          python3,
          M.script,
          mode,
          lintplus.args,
          lintplus.filename,
        },
        config_key or (name .. "_args")
      ),
      interpreter = lintplus.interpreter {
        error = "(.+):(%d+):(%d+): (.+)",
      },
    },
  }
end

return M
