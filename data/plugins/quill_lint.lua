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
local function add(name)
  linters[#linters + 1] = name
end

local python3 = has_binary("python3")

if has_binary("luacheck") then
  add("luacheck")
elseif python3 then
  add("lua")
end

if has_binary("ruff") or has_binary("flake8") or python3 then
  add("python")
end

if has_binary("zig") then
  add("zig")
end

if has_binary("cc") or has_binary("gcc") or has_binary("clang") then
  add("c")
end

if has_binary("c++") or has_binary("g++") or has_binary("clang++") then
  add("cpp")
end

if has_binary("gofmt") then
  add("go")
elseif python3 then
  add("go_syntax")
end

if has_binary("cargo") then
  add("rust")
elseif python3 then
  add("rust_syntax")
end

if has_binary("node") then
  add("javascript")
end

if python3 then
  add("jsx")
  add("json")
  add("css")
  add("html")
  add("env")
  add("markdown")
  add("toml")
end

if has_binary("xmllint") or python3 then
  add("xml")
end

if has_binary("shellcheck") or has_binary("bash") then
  add("shellcheck")
end

if has_binary("sqlfluff") or python3 then
  add("sql")
end

if has_binary("yamllint") or python3 then
  add("yaml")
end

if has_binary("hadolint") or python3 then
  add("dockerfile")
end

if #linters > 0 then
  lintplus.load(linters)
end
lintplus.setup.lint_on_doc_load()
lintplus.setup.lint_on_doc_save()
