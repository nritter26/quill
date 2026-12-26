-- mod-version:3 priority: 99
-- Module: quill_ui
-- Description: Finder dark neon UI for Quill: window bar, tabs, sidebar, status bar.
-- All changes are Lua overrides. No upstream core files are edited.

local core = require "core"
local config = require "core.config"
local style = require "core.style"
local common = require "core.common"
local renderer = require "renderer"
local TitleView = require "core.titleview"
local Node = require "core.node"
local StatusView = require "core.statusview"
local TreeView = require "plugins.treeview"

local function C(hex) return { common.color(hex) } end

local P = {
  background = C "#090911",
  panel      = C "#06060C",
  panel_hi   = C "#151522",
  row        = C "#1C1C2B",
  line       = C "#151522",
  text       = C "#E4E6FF",
  dim        = C "#8582BC",
  cyan       = C "#2EF2E2",
  pink       = C "#FF4FA3",
  yellow     = C "#FFE45C",
  green      = C "#4DF59B",
  purple     = C "#C58BFF",
  sky        = C "#6FC3FF",
  glow_cyan  = C "rgba(46, 242, 226, 0.30)",
  glow_pink  = C "rgba(255, 79, 163, 0.14)",
}

local function lerp(a, b, t) return a + (b - a) * t end

local function mix(c1, c2, t)
  return {
    lerp(c1[1], c2[1], t),
    lerp(c1[2], c2[2], t),
    lerp(c1[3], c2[3], t),
    lerp(c1[4] or 255, c2[4] or 255, t),
  }
end

local function draw_gradient(x, y, w, h, stops, steps)
  steps = steps or 24
  for i = 0, steps - 1 do
    local t = i / (steps - 1)
    local pos = t * (#stops - 1)
    local idx = math.min(math.floor(pos) + 1, #stops - 1)
    local f = pos - math.floor(pos)
    renderer.draw_rect(x + w * i / steps, y, w / steps + 1, h, mix(stops[idx], stops[idx + 1], f))
  end
end

local function draw_circle(cx, cy, r, color)
  local n = 20
  local pts = {}
  for i = 0, n - 1 do
    local a = (i / n) * math.pi * 2
    pts[#pts + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
  end
  pts[#pts + 1] = pts[1]
  renderer.draw_poly(pts, color)
end

local function px(scale) return math.max(1, math.floor(scale * SCALE)) end

-----------------------------------------------------------------------------
-- Branding
-----------------------------------------------------------------------------
function core.compose_window_title(title)
  if title == nil or title == "" then return "Quill" end
  return title .. " - Quill"
end

-----------------------------------------------------------------------------
-- Window bar (Finder-like title bar)
-----------------------------------------------------------------------------
config.borderless = true
config.borderless_outline = true
config.outline_focused = P.cyan
config.outline_unfocused = P.purple

local logo_path = DATADIR .. "/icons/quill.png"
local logo_cache = { key = nil, canvas = nil }

local function get_logo(size)
  if not system.get_file_info(logo_path) then return nil end
  local key = tostring(size)
  if logo_cache.key ~= key then
    local img = canvas.load_image(logo_path)
    if not img then return nil end
    logo_cache.key = key
    logo_cache.canvas = img:scaled(size, size, "linear")
  end
  return logo_cache.canvas
end

local function controls_geometry()
  local d = px(13)
  local gap = px(9)
  return d, gap
end

local function logo_size(self)
  return math.max(0, self.size.y - px(6))
end

local orig_each_control = TitleView.each_control_item

local function ordered_controls(self)
  local by_symbol = {}
  for item in orig_each_control(self) do
    local sym = item.symbol
    if sym == "X" then by_symbol.close = item
    elseif sym == "_" then by_symbol.min = item
    else by_symbol.max = item end
  end
  local out = {}
  if by_symbol.close then out[#out + 1] = by_symbol.close end
  if by_symbol.min then out[#out + 1] = by_symbol.min end
  if by_symbol.max then out[#out + 1] = by_symbol.max end
  return out
end

function TitleView:each_control_item()
  local items = ordered_controls(self)
  local d, gap = controls_geometry()
  local ox, oy = self:get_content_offset()
  local x0 = ox + self.size.x - style.padding.x - (#items * d + math.max(0, #items - 1) * gap)
  local y = oy + (self.size.y - d) / 2
  local i = 0
  return function()
    i = i + 1
    local item = items[i]
    if item then
      return item, x0 + (i - 1) * (d + gap), y, d, d
    end
  end
end

function TitleView:get_menu_bounds()
  local ox, oy = self:get_content_offset()
  local d, gap = controls_geometry()
  local controls = 3 * d + 2 * gap + style.padding.x
  local x = ox + style.padding.x + logo_size(self) + style.padding.x
  return x, oy, math.max(0, ox + self.size.x - controls - x), self.size.y
end

local function control_color(item)
  if item.symbol == "X" then return P.pink end
  if item.symbol == "_" then return P.yellow end
  return P.green
end

function TitleView:draw_window_controls()
  for item, cx, cy, cw, ch in self:each_control_item() do
    local r = cw / 2
    local ccx, ccy = cx + r, cy + r
    local base = control_color(item)
    if item == self.hovered_item then
      draw_circle(ccx, ccy, r + px(4), { base[1], base[2], base[3], 60 })
      draw_circle(ccx, ccy, r + px(2), { base[1], base[2], base[3], 110 })
      draw_circle(ccx, ccy, r, mix(base, { 255, 255, 255, 255 }, 0.25))
    else
      draw_circle(ccx, ccy, r + px(2), { base[1], base[2], base[3], 45 })
      draw_circle(ccx, ccy, r, base)
    end
  end
end

function TitleView:draw()
  self:update_menu_bounds()
  self:configure_hit_test(self.visible)

  local x, y = self.position.x, self.position.y
  local w, h = self.size.x, self.size.y
  local line_h = px(1)

  -- dark panel with a soft top sheen and a neon bottom line
  renderer.draw_rect(x, y, w, h, P.panel)
  renderer.draw_rect(x, y, w, math.floor(h * 0.45), P.panel_hi)
  renderer.draw_rect(x, y + h - line_h * 2, w, line_h, P.glow_cyan)
  draw_gradient(x, y + h - line_h, w, line_h, { P.pink, P.purple, P.cyan }, 32)

  -- Quill logo
  local ox, oy = self:get_content_offset()
  local lsize = math.floor(logo_size(self))
  local lx = ox + style.padding.x
  local ly = oy + math.floor((h - lsize) / 2)
  local logo = lsize > 0 and get_logo(lsize) or nil
  if logo then renderer.draw_canvas(logo, lx, ly) end

  if core.menu_view.bounds then core.menu_view:draw() end

  -- Finder-like title: project name + current file
  local tx = lx + lsize + style.padding.x
  local _, _, available = self:get_menu_bounds()
  local menu_width = 0
  if core.menu_view.bounds then
    local _, _, mw = core.menu_view:get_bounds()
    menu_width = mw
  end
  tx = tx + menu_width
  local max_w = math.max(0, available - menu_width)
  if max_w > 0 then
    local fh = style.font:get_height()
    local ty = oy + math.floor((h - fh) / 2)
    core.push_clip_rect(tx, ty, max_w, fh)
    local cx = tx
    local project_name
    local project = core.root_project and core.root_project()
    if project and project.path then project_name = common.basename(project.path) end
    if project_name and project_name ~= "" then
      cx = common.draw_text(style.font, P.pink, project_name, nil, cx, ty, 0, fh)
      cx = common.draw_text(style.font, P.dim, "  /  ", nil, cx, ty, 0, fh)
    end
    local title = core.window_title or ""
    if project_name and project_name ~= "" then
      -- Pragtical appends " - <project>" to the window title. Skip that part
      -- because the project name is already drawn in front of the title.
      local suffix = " - " .. project_name
      if #title > #suffix and title:sub(-#suffix) == suffix then
        title = title:sub(1, -#suffix - 1)
      end
    end
    if title ~= "" then
      common.draw_text(style.font, P.text, title, nil, cx, ty, 0, fh)
    elseif not project_name then
      common.draw_text(style.font, P.cyan, "Quill", nil, cx, ty, 0, fh)
    end
    core.pop_clip_rect()
  end

  self:draw_window_controls()

  if not self.focused then
    renderer.draw_rect(x, y, w, h, config.borderless_unfocused_overlay)
  end
end

-----------------------------------------------------------------------------
-- Tabs: neon pills with a bright underline on the active tab
-----------------------------------------------------------------------------
function Node:draw_tab_borders(view, is_active, is_hovered, x, y, w, h, standalone)
  local ds = style.divider_size
  renderer.draw_rect(x + w, y + style.padding.y, ds, h - style.padding.y * 2, P.line)
  if standalone then
    renderer.draw_rect(x - 1, y - 1, w + 2, h + 2, P.panel)
  end
  if is_active then
    renderer.draw_rect(x, y, w, h, P.panel_hi)
    renderer.draw_rect(x, y, w, ds, P.line)
    renderer.draw_rect(x + w, y, ds, h, P.line)
    renderer.draw_rect(x - ds, y, ds, h, P.line)
    local u = px(2)
    renderer.draw_rect(x + ds, y + h - u * 2, w - ds * 2, u, P.glow_cyan)
    draw_gradient(x + ds, y + h - u, w - ds * 2, u, { P.cyan, P.sky }, 12)
  elseif is_hovered then
    renderer.draw_rect(x, y, w, h, P.glow_pink)
  end
  return x + ds, y, w - ds * 2, h
end

function Node:draw_tab_title(view, font, is_active, is_hovered, x, y, w, h)
  local text = view and view:get_name() or ""
  local dots_width = font:get_width("…")
  local align = "center"
  if font:get_width(text) > w then
    align = "left"
    local text_len = text:ulen()
    for i = 1, text_len do
      local reduced_text = text:usub(1, text_len - i)
      if font:get_width(reduced_text) + dots_width <= w then
        text = reduced_text .. "…"
        break
      end
    end
  end
  local color = P.dim
  if is_active then color = P.cyan end
  if is_hovered then color = P.pink end
  common.draw_text(font, color, text, align, x, y, w, h)
end

-----------------------------------------------------------------------------
-- Sidebar: Finder-like dark list with neon icons and an active marker
-----------------------------------------------------------------------------
local orig_tree_icon = TreeView.get_item_icon
local orig_tree_text = TreeView.get_item_text

function TreeView:get_item_icon(item, active, hovered)
  local character, font = orig_tree_icon(self, item, active, hovered)
  if active then return character, font, P.cyan end
  if hovered then return character, font, P.pink end
  if item.type == "dir" then return character, font, P.purple end
  return character, font, P.sky
end

function TreeView:get_item_text(item, active, hovered)
  local text, font = orig_tree_text(self, item, active, hovered)
  if active then return text, font, P.text end
  if hovered then return text, font, P.pink end
  return text, font, P.text
end

function TreeView:draw_item_chevron(item, active, hovered, x, y, w, h)
  if item.type == "dir" then
    local chevron_icon = item.expanded and "-" or "+"
    local color = P.purple
    if active then color = P.cyan elseif hovered then color = P.pink end
    common.draw_text(style.icon_font, color, chevron_icon, nil, x, y, 0, h)
  end
  return style.padding.x
end

function TreeView:draw_item_background(item, active, hovered, x, y, w, h)
  if active then
    renderer.draw_rect(self.position.x, y, self.size.x, h, P.row)
    renderer.draw_rect(self.position.x, y, px(2), h, P.cyan)
    renderer.draw_rect(self.position.x + px(2), y, px(6), h, P.glow_cyan)
  elseif hovered then
    renderer.draw_rect(self.position.x, y, self.size.x, h, P.glow_pink)
  end
end

local orig_tree_draw = TreeView.draw
function TreeView:draw()
  orig_tree_draw(self)
  if not self.visible then return end
  -- neon divider on the right edge of the sidebar
  local x, y = self.position.x, self.position.y
  local w, h = self.size.x, self.size.y
  draw_gradient(x + w - px(1), y, px(1), h, { P.cyan, P.purple }, 16)
end

-----------------------------------------------------------------------------
-- Status bar: Finder-style footer with a neon top line
-----------------------------------------------------------------------------
local orig_status_draw = StatusView.draw

function StatusView:draw()
  orig_status_draw(self)
  if not self.visible or self.size.y <= 0 then return end
  local x, y = self.position.x, self.position.y
  local w = self.size.x
  local line_h = px(1)
  renderer.draw_rect(x, y + line_h, w, line_h, P.glow_cyan)
  draw_gradient(x, y, w, line_h, { P.cyan, P.purple, P.pink }, 32)
end

-----------------------------------------------------------------------------
-- Command view: Spotlight-like floating palette in the center
-----------------------------------------------------------------------------
config.commandview_position = "center"
