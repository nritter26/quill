-- Locate an executable in PATH for linter setup.

local function find_binary(name)
  local path = os.getenv("PATH") or ""
  local sep = PLATFORM == "Windows" and ";" or ":"
  local names = { name }
  if PLATFORM == "Windows" then
    names = { name .. ".exe", name .. ".cmd", name }
  end
  for dir in path:gmatch("[^" .. sep .. "]+") do
    for _, candidate_name in ipairs(names) do
      local candidate = dir .. PATHSEP .. candidate_name
      local info = system.get_file_info(candidate)
      if info and info.type ~= "dir" then
        return candidate
      end
    end
  end
  return nil
end

return find_binary
