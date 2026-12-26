-- mod-version:3 priority: 101
-- Module: kickstart_keys
-- Description: Kickstart-style keys for Quill: Space leader, LSP g-prefix
-- mappings, split focus keys and completion keys. Git keys are not included.

local core = require "core"
local config = require "core.config"
local command = require "core.command"
local keymap = require "core.keymap"
local style = require "core.style"
local common = require "core.common"

local ok_vim, vim = pcall(require, "plugins.vim")
if not ok_vim then vim = nil end

local function run(name, ...)
  if not command.is_valid(name) then return false end
  local ok, res = pcall(command.perform, name, ...)
  if not ok then
    core.log("quill: command %s failed: %s", name, tostring(res))
    return false
  end
  return res
end

local function notice(text)
  if vim and vim.echo then
    vim.echo("%s", text)
  else
    core.status_view:show_message(">", style.accent, text)
  end
end

local function show_pending(text)
  if core.status_view and core.status_view.show_message then
    core.status_view:show_message(">", style.accent, text)
  end
end

local function active_doc()
  local view = core.active_view
  if view and view.doc then return view.doc end
end

local function word_under_cursor(doc)
  if not doc then return nil end
  local line, col = doc:get_selection()
  local text = doc.lines[line] or ""
  if text == "" then return nil end
  local non_word = config.non_word_chars or {}
  local function is_word(i)
    if i < 1 or i > #text then return false end
    local c = text:sub(i, i)
    return not non_word[c] and c:match("%S") ~= nil
  end
  if not is_word(col) then col = col + 1 end
  if not is_word(col) then return nil end
  local s, e = col, col
  while is_word(s - 1) do s = s - 1 end
  while is_word(e + 1) do e = e + 1 end
  return text:sub(s, e)
end

local function focus_doc(doc)
  if not doc then return end
  local node = core.root_view and core.root_view.root_node
  if node then
    for _, view in ipairs(node:get_children()) do
      if view.doc == doc then
        local target = node:get_node_for_view(view)
        if target then
          target:set_active_view(view)
          core.set_active_view(view)
          return
        end
      end
    end
  end
end

-- Custom picker commands -----------------------------------------------------

command.add(nil, {
  ["quill:open-buffers"] = function()
    local items = {}
    for _, doc in ipairs(core.docs) do
      local name = doc:get_name()
      if doc.is_unsaved then name = name .. " (unsaved)" end
      items[#items + 1] = { text = name, doc = doc }
    end
    if #items == 0 then return end
    core.command_view:enter("Open Buffer", {
      show_suggestions = true,
      get_suggestion_id = function(item) return item.text end,
      suggest = function(text)
        if not text or text == "" then return items end
        local lower = text:lower()
        local out = {}
        for _, it in ipairs(items) do
          if it.text:lower():find(lower, 1, true) then out[#out + 1] = it end
        end
        return out
      end,
      submit = function(_, item)
        if item and item.doc then focus_doc(item.doc) end
      end,
    })
  end,

  ["quill:recent-files"] = function()
    local items = {}
    for _, filename in ipairs(core.visited_files or {}) do
      items[#items + 1] = { text = common.home_encode(filename), filename = filename }
    end
    if #items == 0 then
      notice("No recent files yet")
      return
    end
    core.command_view:enter("Recent Files", {
      show_suggestions = true,
      get_suggestion_id = function(item) return item.text end,
      suggest = function(text)
        if not text or text == "" then return items end
        local lower = text:lower()
        local out = {}
        for _, it in ipairs(items) do
          if it.text:lower():find(lower, 1, true) then out[#out + 1] = it end
        end
        return out
      end,
      submit = function(_, item)
        if item and item.filename then core.open_file(item.filename) end
      end,
    })
  end,

  ["quill:search-word"] = function()
    local doc = active_doc()
    local word = word_under_cursor(doc)
    if not word or word == "" then
      notice("No word under cursor")
      return
    end
    local ok, projectsearch = pcall(require, "plugins.projectsearch")
    if ok and projectsearch and projectsearch.toggle then
      projectsearch.toggle({ text = word, run = true })
    else
      notice("Project search plugin is not loaded")
    end
  end,

  ["quill:search-editorconfig"] = function()
    local project = core.root_project and core.root_project()
    local path = project and project.path
    if not path then return end
    local filename = path .. PATHSEP .. ".editorconfig"
    if system.get_file_info(filename) then
      core.open_file(filename)
    else
      notice("No .editorconfig in this project")
    end
  end,

  ["quill:search-open-files"] = function()
    core.command_view:enter("Search in Open File", {
      show_suggestions = true,
      get_suggestion_id = function(item) return item.text end,
      suggest = function(text)
        local out = {}
        local lower = (text or ""):lower()
        for _, doc in ipairs(core.docs) do
          local name = doc:get_name()
          if lower == "" or name:lower():find(lower, 1, true) then
            out[#out + 1] = { text = name, doc = doc }
          end
        end
        return out
      end,
      submit = function(_, item)
        if item and item.doc then
          focus_doc(item.doc)
          run("find-replace:find")
        end
      end,
    })
  end,

  ["quill:show-keymaps"] = function()
    local items = {}
    for stroke, cmds in pairs(keymap.map or {}) do
      if type(cmds) ~= "table" then cmds = { cmds } end
      for _, cmd in ipairs(cmds) do
        if type(cmd) == "string" then
          items[#items + 1] = {
            text = string.format("%-24s %s", stroke, command.prettify_name(cmd)),
            cmd = cmd,
          }
        end
      end
    end
    table.sort(items, function(a, b) return a.text:lower() < b.text:lower() end)
    core.command_view:enter("Keymaps", {
      show_suggestions = true,
      get_suggestion_id = function(item) return item.text end,
      suggest = function(text)
        if not text or text == "" then return items end
        local lower = text:lower()
        local out = {}
        for _, it in ipairs(items) do
          if it.text:lower():find(lower, 1, true) then out[#out + 1] = it end
        end
        return out
      end,
      submit = function(_, item)
        if item and item.cmd then run(item.cmd) end
      end,
    })
  end,

  ["quill:format"] = function()
    if not run("formatter:format-doc") then
      run("lsp:format-document")
    end
  end,

  ["quill:inlay-hints"] = function()
    notice("Inlay hints are not supported by the bundled LSP plugin")
  end,
})

-- Leader tables --------------------------------------------------------------
-- Space:
--   q   diagnostics list            f   format document
--   /   find in this file           space  open buffers
--   s f search files                s g  grep project
--   s w grep current word           s d  document diagnostics
--   s r repeat last find            s .  recent files
--   s c commands                    s k  keymaps
--   s n search .editorconfig        s /  search open files
--   t h toggle inlay hints (not available)
local function run_leader_s(next_key)
  if next_key == "f" then return run("core:find-file") end
  if next_key == "g" then return run("project-search:find") end
  if next_key == "w" then return run("quill:search-word") end
  if next_key == "d" then return run("lsp:view-document-diagnostics") end
  if next_key == "r" then return run("find-replace:repeat-find") end
  if next_key == "." then return run("quill:recent-files") end
  if next_key == "c" then return run("core:find-command") end
  if next_key == "k" then return run("quill:show-keymaps") end
  if next_key == "n" then return run("quill:search-editorconfig") end
  if next_key == "/" then return run("quill:search-open-files") end
  return false
end

local function run_leader(first_key)
  if first_key == "q" then return run("lsp:view-all-diagnostics") end
  if first_key == "f" then return run("quill:format") end
  if first_key == "/" then return run("find-replace:find") end
  if first_key == " " then return run("quill:open-buffers") end
  return false
end

local function run_g_r(key)
  if key == "d" then return run("lsp:goto-definition") end
  if key == "r" then return run("lsp:find-references") end
  if key == "i" then return run("lsp:goto-implementation") end
  if key == "n" then return run("lsp:rename-symbol") end
  if key == "a" then return run("lsp:code-action") end
  if key == "D" then
    notice("Declaration jump is not supported by the bundled LSP plugin")
    return false
  end
  if key == "t" then
    notice("Type definition is not supported by the bundled LSP plugin")
    return false
  end
  return false
end

-- Input interception ---------------------------------------------------------
local orig_on_event = core.on_event
local pending = "" -- "", "L", "Ls", "Lt", "g", "gr"

local function set_pending(v)
  pending = v
  core.quill = core.quill or {}
  core.quill.key_pending = v
end

local function vim_normal_mode()
  return vim and vim.mode == "normal"
    and core.active_view and core.active_view.doc
    and core.active_view.doc.filename
end

function core.on_event(ev_type, a, ...)
  if ev_type == "textinput" and a and #a == 1 and vim_normal_mode() then
    local ch = a
    if pending == "" then
      if ch == " " then
        set_pending("L")
        show_pending("LEADER")
        return true
      elseif ch == "g" then
        set_pending("g")
        return true
      end
    elseif pending == "L" then
      if ch == "s" then
        set_pending("Ls")
        show_pending("LEADER s")
        return true
      elseif ch == "t" then
        set_pending("Lt")
        show_pending("LEADER t")
        return true
      end
      set_pending("")
      run_leader(ch)
      return true
    elseif pending == "Ls" then
      set_pending("")
      run_leader_s(ch)
      return true
    elseif pending == "Lt" then
      set_pending("")
      if ch == "h" then run("quill:inlay-hints") end
      return true
    elseif pending == "g" then
      if ch == "r" then
        set_pending("gr")
        show_pending("g r")
        return true
      elseif ch == "O" then
        set_pending("")
        run("lsp:view-document-symbols")
        return true
      elseif ch == "W" then
        set_pending("")
        run("lsp:find-workspace-symbol")
        return true
      end
      set_pending("")
      -- Not a Quill mapping: replay both keys to the Vim plugin.
      orig_on_event("textinput", "g", ...)
      orig_on_event("textinput", ch, ...)
      return true
    elseif pending == "gr" then
      set_pending("")
      run_g_r(ch)
      return true
    end
    return orig_on_event(ev_type, a, ...)
  end

  if ev_type == "keypressed" and pending ~= "" then
    local is_modifier = type(a) == "string" and (
      a:match("ctrl$") or a:match("shift$") or a:match("alt$") or a:match("gui$") or a:match("meta$")
    )
    if a == "escape" then
      set_pending("")
    elseif type(a) == "string" and #a > 1 and a ~= "space" and not is_modifier then
      -- Backspace, arrows, function keys and similar: drop the pending leader.
      set_pending("")
    end
  end

  return orig_on_event(ev_type, a, ...)
end

-- Direct keymaps -------------------------------------------------------------
keymap.add({
  ["ctrl+h"] = "root:switch-to-left",
  ["ctrl+j"] = "root:switch-to-down",
  ["ctrl+k"] = "root:switch-to-up",
  ["ctrl+l"] = "root:switch-to-right",
}, true)

keymap.add({
  ["ctrl+y"] = "autocomplete:complete",
  ["ctrl+n"] = "autocomplete:next",
  ["ctrl+p"] = "autocomplete:previous",
}, true)

core.quill = core.quill or {}
core.quill.leader = "space"
