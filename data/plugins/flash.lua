-- mod-version:3 priority: 102
-- Module: flash
-- Description: Flash-style jump labels. In Vim normal mode press `s`, type a
-- query to match visible lines, press Enter to show labels, then press a
-- label to jump. Esc cancels. Backspace removes the last query character.

local core = require "core"
local style = require "core.style"
local common = require "core.common"
local renderer = require "renderer"
local DocView = require "core.docview"

local ok_vim, vim = pcall(require, "plugins.vim")
if not ok_vim then vim = nil end

local ALPHABET = "asdfghjklqwertyuiopzxcvbnm"

local function C(hex) return { common.color(hex) } end
local COLORS = {
  badge = C "#FF4FA3",
  badge_text = C "#090911",
  glow = C "rgba(46, 242, 226, 0.35)",
  match = C "rgba(46, 242, 226, 0.18)",
}

local state = nil -- { view, query, matches, labels }

local function cancel()
  state = nil
  if core.status_view then
    core.status_view.message = nil
  end
  core.redraw = true
end

local function find_matches(view, query)
  local matches = {}
  if query == "" then return matches end
  local doc = view.doc
  local minline, maxline = view:get_visible_line_range()
  local needle = query:lower()
  for line = minline, maxline do
    local text = doc.lines[line]
    if text then
      local lower = text:lower()
      local start = 1
      while #matches < #ALPHABET do
        local s, e = lower:find(needle, start, true)
        if not s then break end
        local label = ALPHABET:sub(#matches + 1, #matches + 1)
        matches[#matches + 1] = { line = line, col = s, finish = math.min(e + 1, #text + 1), label = label }
        start = e + 1
      end
      if #matches >= #ALPHABET then break end
    end
  end
  return matches
end

local function refresh(show_labels)
  if not state then return end
  state.matches = find_matches(state.view, state.query)
  local text
  if show_labels or #state.matches == 0 then
    text = string.format("Flash: %s  (%d matches)", state.query, #state.matches)
  else
    text = string.format("Flash: %s  (Enter to pick a label)", state.query)
  end
  if core.status_view and core.status_view.show_message then
    core.status_view:show_message("S", style.accent, text)
  end
  core.redraw = true
end

local function jump_to(match)
  local view = state.view
  view.doc:set_selection(match.line, match.col, match.line, match.col)
  cancel()
end

local function select_label(ch)
  if not state or not state.labels then return false end
  for _, m in ipairs(state.matches) do
    if m.label == ch then
      jump_to(m)
      return true
    end
  end
  return false
end

local orig_on_event = core.on_event

local function flash_allowed()
  if not vim or vim.mode ~= "normal" then return false end
  local view = core.active_view
  if not view or not view:is(DocView) then return false end
  if not view.doc.filename then return false end
  local kp = core.quill and core.quill.key_pending
  if kp and kp ~= "" then return false end
  return true
end

function core.on_event(type, a, ...)
  if state then
    if type == "keypressed" then
      if a == "escape" then
        cancel()
        return true
      elseif a == "backspace" then
        if state.labels then
          state.labels = false
        else
          state.query = state.query:sub(1, -2)
        end
        refresh(false)
        return true
      elseif a == "return" or a == "keypad enter" then
        if not state.labels and #state.matches > 0 then
          state.labels = true
          refresh(true)
        end
        return true
      end
      return true
    elseif type == "textinput" and a then
      if state.labels then
        if not select_label(a) then
          state.labels = false
          refresh(false)
        end
      else
        state.query = state.query .. a
        refresh(false)
      end
      return true
    end
    return true
  end

  if type == "textinput" and a == "s" and flash_allowed() then
    state = { view = core.active_view, query = "", matches = {}, labels = false }
    refresh(false)
    return true
  end

  return orig_on_event(type, a, ...)
end

-- Draw labels on top of the document view ------------------------------------
local orig_draw = DocView.draw

function DocView:draw()
  orig_draw(self)
  if not (state and state.view == self) then return end
  if #state.matches == 0 then return end

  local fh = style.font:get_height()
  local pad = math.max(2, math.floor(2 * SCALE))
  local miny = self.position.y
  local maxy = self.position.y + self.size.y

  for _, m in ipairs(state.matches) do
    local x, y = self:get_line_screen_position(m.line, m.col)
    local x2 = self:get_line_screen_position(m.line, m.finish)
    local mw = math.max(1, x2 - x)
    -- soft highlight over the matched text
    renderer.draw_rect(x, y, mw, fh, COLORS.match)

    if state.labels then
      local lw = style.font:get_width(m.label) + pad * 2
      local lh = fh + pad * 2
      local lx = x
      local ly = y - lh - pad
      if ly < miny then ly = y + fh + pad end
      if ly + lh > maxy then ly = y end
      local g = math.max(1, math.floor(2 * SCALE))
      renderer.draw_rect(lx - g, ly - g, lw + g * 2, lh + g * 2, COLORS.glow)
      renderer.draw_rect(lx, ly, lw, lh, COLORS.badge)
      common.draw_text(style.font, COLORS.badge_text, m.label, "center", lx, ly, lw, lh)
    end
  end
end

core.quill = core.quill or {}
core.quill.flash = true
