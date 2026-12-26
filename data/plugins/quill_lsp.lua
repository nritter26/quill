-- mod-version:3 priority: 98
-- Module: quill_lsp
-- Description: Use language servers from PATH when they exist. Falls back to
-- the bundled lsp_* plugin defaults (ppm-installed binaries) when not found.

local core = require "core"
local config = require "core.config"

local function find_binary(name)
  local path = os.getenv("PATH") or ""
  local sep = PLATFORM == "Windows" and ";" or ":"
  local names = { name }
  if PLATFORM == "Windows" then names = { name .. ".exe", name .. ".cmd", name } end
  for dir in path:gmatch("[^" .. sep .. "]+") do
    for _, n in ipairs(names) do
      local candidate = dir .. PATHSEP .. n
      local info = system.get_file_info(candidate)
      if info and info.type ~= "dir" then
        return candidate
      end
    end
  end
  return nil
end

local function set_config(name, tbl)
  config.plugins[name] = tbl
end

-- Go
local gopls = find_binary("gopls")
if gopls then
  set_config("lsp_go", {
    command = { gopls },
    env = { PATH = os.getenv("PATH") or "" },
  })
end

-- Zig (the bundled lsp_zig plugin reads config.plugins.lsp_zls)
local zls = find_binary("zls")
if zls then
  set_config("lsp_zls", { command = { zls } })
end

-- C
local clangd = find_binary("clangd")
if clangd then
  set_config("lsp_c", { command = { clangd } })
end

-- Rust
local rust_analyzer = find_binary("rust-analyzer")
if rust_analyzer then
  set_config("lsp_rust", { command = { rust_analyzer } })
end

-- Python
local pyright = find_binary("pyright-langserver") or find_binary("pyright")
local ruff = find_binary("ruff")
if pyright or ruff then
  set_config("lsp_python", {
    pyright = pyright and { command = { pyright, "--stdio" } } or false,
    ruff = ruff and { command = { ruff, "server" } } or false,
  })
end

-- JavaScript / TypeScript
local tsserver = find_binary("typescript-language-server")
if tsserver then
  set_config("lsp_typescript", { command = { tsserver, "--stdio" } })
end

-- Bash
local bashls = find_binary("bash-language-server")
if bashls then
  set_config("lsp_bash", { command = { bashls, "start" } })
end

-- YAML
local yamlls = find_binary("yaml-language-server")
if yamlls then
  set_config("lsp_yaml", { command = { yamlls, "--stdio" } })
end

-- Lua
local sumneko = find_binary("lua-language-server")
if sumneko then
  set_config("lsp_lua", { command = { sumneko } })
end

core.quill = core.quill or {}
core.quill.lsp_path_scan = true
