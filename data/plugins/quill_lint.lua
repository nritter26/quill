-- mod-version:3 priority: 97
-- Module: quill_lint
-- Description: Load the bundled lint+ linters and enable automatic linting.

local config = require "core.config"
local find_binary = require "plugins.lintplus.findbin"
local lintplus = require "plugins.lintplus"

if type(config.lint) ~= "table" then
  config.lint = {}
end
if config.lint.inline_messages == nil then
  config.lint.inline_messages = {
    error = true,
    warning = true,
    info = false,
    hint = false,
  }
end
config.lint.lens_style = config.lint.lens_style or "solid"

local linters = {}
local function has_binary(name)
  return find_binary(name) ~= nil
end

if has_binary("luacheck") then
  linters[#linters + 1] = "luacheck"
end
if has_binary("ruff") or has_binary("flake8") or has_binary("python3") then
  linters[#linters + 1] = "python"
end
if has_binary("zig") then
  linters[#linters + 1] = "zig"
end
if has_binary("cc") or has_binary("gcc") or has_binary("clang") then
  linters[#linters + 1] = "c"
end
if has_binary("c++") or has_binary("g++") or has_binary("clang++") then
  linters[#linters + 1] = "cpp"
end
if has_binary("gofmt") then
  linters[#linters + 1] = "go"
end
if has_binary("cargo") then
  linters[#linters + 1] = "rust"
end
if has_binary("node") then
  linters[#linters + 1] = "javascript"
end
if has_binary("eslint") then
  linters[#linters + 1] = "typescript"
end
if has_binary("shellcheck") or has_binary("bash") then
  linters[#linters + 1] = "shellcheck"
end
if has_binary("sqlfluff") then
  linters[#linters + 1] = "sql"
end
if has_binary("yamllint") then
  linters[#linters + 1] = "yaml"
end
if has_binary("python3") then
  linters[#linters + 1] = "toml"
end
if has_binary("hadolint") then
  linters[#linters + 1] = "dockerfile"
end

if #linters > 0 then
  lintplus.load(linters)
end
lintplus.setup.lint_on_doc_load()
lintplus.setup.lint_on_doc_save()
