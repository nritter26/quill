-- mod-version:3 priority: 103
-- Module: quill_ui
-- Description: VS Code-like flat dark UI for Quill.
-- All changes are Lua overrides. No upstream core files are edited.

local core = require "core"
local config = require "core.config"
local style = require "core.style"
local common = require "core.common"
local renderer = require "renderer"
local StatusView = require "core.statusview"
local TreeView = require "plugins.treeview"
local Node = require "core.node"

local function C(hex) return { common.color(hex) } end

local P = {
  background   = C "#1e1e1e",
  panel        = C "#252526",
  panel_alt    = C "#2d2d30",
  tab_inactive = C "#2d2d2d",
  tab_hover    = C "#2a2d2d",
  line         = C "#2b2b2b",
  text         = C "#cccccc",
  text_bright  = C "#ffffff",
  dim          = C "#969696",
  accent       = C "#007acc",
  row_active   = C "#094771",
  row_hover    = C "#2a2d2d",
  status_bg    = C "#007acc",
  status_text  = C "#ffffff",
  status_dim   = C "#cce8ff",
  icon_file    = C "#9cdcfe",
  icon_dir     = C "#dcb67a",
}

local function px(scale) return math.max(1, math.floor(scale * SCALE)) end

-----------------------------------------------------------------------------
-- Branding
-----------------------------------------------------------------------------
function core.compose_window_title(title)
  if title == nil or title == "" then return "Quill" end
  return title .. " - Quill"
end

-----------------------------------------------------------------------------
-- Native window title bar and system window controls are used instead of
-- the custom borderless title bar. The settings live in quill_defaults.lua.

-----------------------------------------------------------------------------
-- File icons: Papirus SVG icons for files, folders and tabs
-----------------------------------------------------------------------------
local PAPIRUS_DIR = DATADIR .. "/icons/papirus"
local PAPIRUS_EXT = {
  c = "text-x-csrc", h = "text-x-chdr",
  cpp = "text-x-c++src", cc = "text-x-c++src", cxx = "text-x-c++src",
  hpp = "text-x-c++hdr", hh = "text-x-c++hdr", hxx = "text-x-c++hdr",
  py = "text-x-python", pyw = "text-x-python", pyc = "application-x-python-bytecode",
  js = "application-x-javascript", cjs = "application-x-javascript",
  mjs = "application-x-javascript", jsx = "application-x-javascript",
  ts = "application-x-javascript", tsx = "application-x-javascript",
  java = "text-x-java", go = "text-x-go", rs = "text-x-rust",
  rb = "text-x-ruby", gemspec = "text-x-ruby", php = "application-x-php",
  lua = "text-x-lua", cs = "text-x-csharp",
  kt = "text-x-kotlin", kts = "text-x-kotlin", scala = "text-x-scala",
  sc = "text-x-scala", pl = "text-x-perl", pm = "text-x-perl",
  zig = "text-x-zig", vue = "text-x-vue", dart = "text-x-dart",
  ex = "text-x-elixir", exs = "text-x-elixir",
  erl = "text-x-erlang", hrl = "text-x-erlang", hs = "text-x-haskell",
  nix = "text-x-nix", nim = "text-x-nim", r = "text-x-r",
  jl = "text-x-generic", m = "text-x-objcsrc", mm = "text-x-objc++src",
  txt = "text-x-generic", text = "text-x-generic", log = "text-x-log",
  md = "text-markdown", markdown = "text-markdown", rst = "text-markdown",
  html = "text-html", htm = "text-html", xml = "application-xml",
  css = "text-css", scss = "text-css", sass = "text-css", less = "text-css",
  yaml = "application-yaml", yml = "application-yaml", toml = "application-toml",
  json = "application-json", jsonc = "application-json",
  ipynb = "application-x-ipynb+json",
  sh = "application-x-shellscript", bash = "application-x-shellscript",
  zsh = "application-x-shellscript", fish = "application-x-shellscript",
  sql = "application-sql", db = "application-vnd.sqlite3",
  sqlite = "application-vnd.sqlite3", sqlite3 = "application-vnd.sqlite3",
  pdf = "application-pdf", png = "image-x-png", jpg = "image-x-jpeg",
  jpeg = "image-x-jpeg", gif = "image-gif", svg = "image-x-svg+xml",
  bmp = "image-x-generic", webp = "image-x-generic", ico = "image-x-generic",
  wav = "audio-x-wav", flac = "audio-x-flac", mp3 = "audio-x-mpeg",
  ogg = "audio-x-mpeg", opus = "audio-x-mpeg", m4a = "audio-x-mpeg",
  mp4 = "video-x-generic", webm = "video-x-generic", mkv = "video-x-generic",
  avi = "video-x-generic", mov = "video-x-generic",
  ttf = "font-ttf", otf = "font-x-generic", woff = "font-x-generic",
  woff2 = "font-x-generic",
  zip = "application-zip", tar = "application-x-tar", gz = "application-x-gzip",
  tgz = "application-x-compressed-tar", bz2 = "application-x-bzip2",
  xz = "application-x-archive", ["7z"] = "application-x-7z-compressed",
  rar = "application-vnd.rar", zst = "application-x-archive",
  deb = "application-vnd.debian.binary-package", rpm = "application-x-rpm",
  iso = "application-x-cd-image", torrent = "application-x-bittorrent",
  exe = "application-x-executable", appimage = "application-vnd.appimage",
  bin = "application-x-executable", out = "application-x-executable",
  so = "application-x-executable",
  odt = "application-vnd.oasis.opendocument.text",
  ods = "application-vnd.oasis.opendocument.spreadsheet",
  odp = "application-vnd.oasis.opendocument.presentation",
  docx = "application-vnd.openxmlformats-officedocument.wordprocessingml.document",
  xlsx = "application-vnd.openxmlformats-officedocument.spreadsheetml.sheet",
  pptx = "application-vnd.openxmlformats-officedocument.presentationml.presentation",
  tex = "text-x-tex", bib = "text-x-bibtex", diff = "text-x-diff",
  patch = "text-x-patch", make = "text-x-makefile", mk = "text-x-makefile",
  cmake = "text-x-cmake",
  conf = "text-x-generic", cfg = "text-x-generic", ini = "text-x-generic",
  env = "text-x-generic",
}
local PAPIRUS_FILENAMES = {
  dockerfile = "text-x-script", containerfile = "text-x-script",
  makefile = "text-x-makefile", gnumakefile = "text-x-makefile",
  ["cmakelists.txt"] = "text-x-cmake",
  readme = "text-x-readme", copying = "text-x-copying",
  license = "text-x-copying", licence = "text-x-copying",
  authors = "text-x-authors", changelog = "text-x-log",
}

local function papirus_name_for(item)
  if not item then return nil end
  if item.type == "dir" then
    return item.expanded and "folder-open" or "folder"
  end
  local name = item.name or ""
  local lower = name:lower()
  local icon = PAPIRUS_FILENAMES[lower]
  if not icon then
    local ext = lower:match("%.([^%.]+)$")
    icon = ext and PAPIRUS_EXT[ext]
  end
  return icon or "text-x-generic"
end

local icon_cache = {}
local icon_cache_scale = SCALE
local function paper_icon_size()
  return math.max(12, math.floor(16 * SCALE))
end

local function get_papirus_icon(name)
  if not name then return nil end
  if icon_cache_scale ~= SCALE then
    icon_cache = {}
    icon_cache_scale = SCALE
  end
  local size = paper_icon_size()
  local key = name .. ":" .. size
  local cached = icon_cache[key]
  if cached ~= nil then return cached or nil end
  local path = PAPIRUS_DIR .. "/" .. name .. ".svg"
  local image
  if system.get_file_info(path) then
    local ok, result = pcall(canvas.load_svg_image, path, size, size)
    if ok then image = result end
  end
  icon_cache[key] = image or false
  return image
end

local orig_draw_item_icon = TreeView.draw_item_icon
function TreeView:draw_item_icon(item, active, hovered, x, y, w, h)
  local enabled = not config.plugins.nerdicons
    or config.plugins.nerdicons.draw_treeview_icons ~= false
  local image = enabled and get_papirus_icon(papirus_name_for(item))
  if image then
    local size = paper_icon_size()
    renderer.draw_canvas(image, x, y + math.max(0, (h - size) / 2))
    return size + math.max(4, math.floor(6 * SCALE))
  end
  return orig_draw_item_icon(self, item, active, hovered, x, y, w, h)
end

-----------------------------------------------------------------------------
-- Tabs: flat VS Code-style tabs with a blue top accent on the active tab
-----------------------------------------------------------------------------
function Node:draw_tab_borders(view, is_active, is_hovered, x, y, w, h, standalone)
  local ds = style.divider_size
  if standalone then
    renderer.draw_rect(x - 1, y - 1, w + 2, h + 2, P.background)
  end

  if is_active then
    renderer.draw_rect(x, y, w, h, P.background)
    renderer.draw_rect(x, y, w, px(2), P.accent)
    renderer.draw_rect(x, y + h - ds, w, ds, P.line)
    renderer.draw_rect(x + w, y, ds, h, P.line)
    renderer.draw_rect(x - ds, y, ds, h, P.line)
  elseif is_hovered then
    renderer.draw_rect(x, y, w, h, P.tab_hover)
    renderer.draw_rect(x + w, y, ds, h, P.line)
  else
    renderer.draw_rect(x, y, w, h, P.tab_inactive)
    renderer.draw_rect(x + w, y, ds, h, P.line)
  end

  return x + ds, y, w - ds * 2, h
end

function Node:draw_tab_title(view, font, is_active, is_hovered, x, y, w, h)
  local text = view and view:get_name() or ""
  local color = P.dim
  if is_active then color = P.text_bright end
  if is_hovered and not is_active then color = P.text end
  local inset = px(6)
  local text_x = x + inset
  local show_icons = not config.plugins.nerdicons
    or config.plugins.nerdicons.draw_tab_icons ~= false
  if show_icons then
    local image = get_papirus_icon(papirus_name_for({ type = "file", name = text }))
    if image then
      local size = paper_icon_size()
      renderer.draw_canvas(image, x + inset, y + math.max(0, (h - size) / 2))
      text_x = x + inset + size + px(6)
    end
  end
  local text_w = math.max(0, x + w - px(6) - text_x)
  local dots_width = font:get_width("…")
  if font:get_width(text) > text_w then
    local text_len = text:ulen()
    for i = 1, text_len do
      local reduced_text = text:usub(1, text_len - i)
      if font:get_width(reduced_text) + dots_width <= text_w then
        text = reduced_text .. "…"
        break
      end
    end
  end
  common.draw_text(font, color, text, nil, text_x, y, text_w, h)
end

-----------------------------------------------------------------------------
-- Sidebar: flat VS Code-style file list
-----------------------------------------------------------------------------
local orig_tree_icon = TreeView.get_item_icon
local orig_tree_text = TreeView.get_item_text

function TreeView:get_item_icon(item, active, hovered)
  local character, font = orig_tree_icon(self, item, active, hovered)
  if active then return character, font, P.text_bright end
  if hovered then return character, font, P.text end
  if item.type == "dir" then return character, font, P.icon_dir end
  return character, font, P.icon_file
end

function TreeView:get_item_text(item, active, hovered)
  local text, font = orig_tree_text(self, item, active, hovered)
  if active then return text, font, P.text_bright end
  if hovered then return text, font, P.text end
  return text, font, P.text
end

function TreeView:draw_item_background(item, active, hovered, x, y, w, h)
  if active then
    renderer.draw_rect(self.position.x, y, self.size.x, h, P.row_active)
  elseif hovered then
    renderer.draw_rect(self.position.x, y, self.size.x, h, P.row_hover)
  end
end

local orig_tree_draw = TreeView.draw
function TreeView:draw()
  orig_tree_draw(self)
  if not self.visible then return end
  local x, y = self.position.x, self.position.y
  local w, h = self.size.x, self.size.y
  renderer.draw_rect(x + w - px(1), y, px(1), h, P.line)
end

-----------------------------------------------------------------------------
-- Status bar: VS Code blue footer
-----------------------------------------------------------------------------
local orig_status_draw = StatusView.draw

function StatusView:draw()
  local old_bg = style.background2
  local old_text = style.text
  local old_dim = style.dim
  local old_accent = style.accent
  style.background2 = P.status_bg
  style.text = P.status_text
  style.dim = P.status_dim
  style.accent = P.status_text
  local ok, err = pcall(orig_status_draw, self)
  style.background2 = old_bg
  style.text = old_text
  style.dim = old_dim
  style.accent = old_accent
  if not ok then error(err) end
end

-----------------------------------------------------------------------------
-- Command view stays centered.
-----------------------------------------------------------------------------
config.commandview_position = "center"
