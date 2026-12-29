-- mod-version:3
local core = require "core"
local config = require "core.config"
local command = require "core.command"
local common = require "core.common"
local style = require "core.style"
local Doc = require "core.doc"
local DocView = require "core.docview"
local StatusView = require "core.statusview"

config.plugins.wakatime = common.merge({
  enabled = false,
  cli_path = nil,              -- Optional explicit path to wakatime-cli binary
  api_key = nil,               -- Optional override; otherwise ~/.wakatime.cfg is used
  api_url = nil,               -- Optional custom endpoint (e.g., Hackatime / self-hosted)
  heartbeat_interval = 120,    -- Seconds between heartbeats on the same file
  edit_debounce_sec = 2,       -- Minimum seconds between edit-triggered checks
  show_in_status = true,       -- Show today's coding time in status bar
  status_refresh_sec = 60,     -- Poll interval for `wakatime-cli --today`
  status_max_len = 28,         -- Truncate long CLI output in status bar
  debug = false,
}, config.plugins.wakatime)

local PLUGIN_VERSION = "0.2.0"
local PLUGIN_AGENT = "lite-xl/" .. (VERSION or "unknown") .. " lite-xl-wakatime/" .. PLUGIN_VERSION

local state = {
  last_file = nil,
  last_sent = 0,
  last_edit_check = 0,
  last_status_poll = 0,
  in_flight_today = false,
  today_text = "WakaTime",
  cli_bin = nil,
  missing_cli_warned = false,
  shutting_down = false,
}

local function trim(s)
  if not s then return "" end
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function log(msg)
  if config.plugins.wakatime.debug then
    core.log_quiet("[wakatime] %s", msg)
  end
end

local function is_windows()
  return PLATFORM == "Windows"
end

local function get_home_dir()
  local env_key = is_windows() and "USERPROFILE" or "HOME"
  return trim(os.getenv(env_key) or "")
end

local function get_cfg_path()
  local home = get_home_dir()
  if home == "" then return nil end
  local sep = is_windows() and "\\" or "/"
  return home .. sep .. ".wakatime.cfg"
end

local function file_exists(path)
  if not path or path == "" then return false end
  local f = io.open(path, "r")
  if f then
    f:close()
    return true
  end
  return false
end

local function find_cli()
  if state.cli_bin and file_exists(state.cli_bin) then
    return state.cli_bin
  end

  local explicit = trim(config.plugins.wakatime.cli_path or "")
  if explicit ~= "" and file_exists(explicit) then
    state.cli_bin = explicit
    return state.cli_bin
  end

  local home = get_home_dir()
  local candidates = {}

  if home ~= "" then
    if is_windows() then
      table.insert(candidates, home .. "\\.wakatime\\wakatime-cli-windows-amd64.exe")
      table.insert(candidates, home .. "\\.wakatime\\wakatime-cli-windows-arm64.exe")
      table.insert(candidates, home .. "\\.wakatime\\wakatime-cli.exe")
    else
      table.insert(candidates, home .. "/.wakatime/wakatime-cli")
      table.insert(candidates, home .. "/.wakatime/wakatime-cli-darwin-arm64")
      table.insert(candidates, home .. "/.wakatime/wakatime-cli-darwin-amd64")
      table.insert(candidates, home .. "/.wakatime/wakatime-cli-linux-amd64")
      table.insert(candidates, home .. "/.wakatime/wakatime-cli-linux-arm64")
      table.insert(candidates, "/opt/homebrew/bin/wakatime-cli")
      table.insert(candidates, "/usr/local/bin/wakatime-cli")
      table.insert(candidates, "/usr/bin/wakatime-cli")
    end
  end

  for _, path in ipairs(candidates) do
    if file_exists(path) then
      state.cli_bin = path
      return state.cli_bin
    end
  end

  -- Fallback to PATH lookup only after checking explicit locations
  state.cli_bin = is_windows() and "wakatime-cli.exe" or "wakatime-cli"
  return state.cli_bin
end

local function sanitize_status_text(raw)
  local cleaned = trim(raw or "")
  -- Strip ANSI escape sequences
  cleaned = cleaned:gsub("\27%[[0-9;]*[a-zA-Z]", "")
  -- Keep only the first non-empty line
  for line in cleaned:gmatch("[^\r\n]+") do
    line = trim(line)
    if line ~= "" then
      cleaned = line
      break
    end
  end
  if cleaned == "" or cleaned:lower():find("error") or cleaned:lower():find("invalid") then
    return nil
  end
  local max_len = config.plugins.wakatime.status_max_len or 28
  if #cleaned > max_len then
    cleaned = cleaned:sub(1, max_len - 1) .. "…"
  end
  return cleaned
end

local function write_api_key_to_cfg(api_key)
  local cfg_path = get_cfg_path()
  if not cfg_path then
    return false, "Could not determine home directory for .wakatime.cfg"
  end

  local content = ""
  local f = io.open(cfg_path, "r")
  if f then
    content = f:read("*a") or ""
    f:close()
  end

  local key_line = "api_key = " .. api_key
  if content:match("api_key%s*=%s*[^\r\n]*") then
    content = content:gsub("api_key%s*=%s*[^\r\n]*", key_line, 1)
  elseif content:match("%[settings%]") then
    content = content:gsub("%[settings%]", "[settings]\n" .. key_line, 1)
  else
    local prefix = content ~= "" and (content:match("\n$") and "" or "\n") or ""
    content = content .. prefix .. "[settings]\n" .. key_line .. "\n"
  end

  local out, err = io.open(cfg_path, "w")
  if not out then
    return false, err or "Failed to write .wakatime.cfg"
  end
  out:write(content)
  out:close()
  return true, cfg_path
end

local function run_cli(args, on_exit, on_spawn)
  if state.shutting_down then return end

  local bin = find_cli()
  if not bin then
    if not state.missing_cli_warned then
      state.missing_cli_warned = true
      core.log_quiet("[wakatime] wakatime-cli not found; install it to track time.")
    end
    if on_exit then on_exit(-1, "") end
    return
  end

  local cmd = { bin }
  for _, a in ipairs(args) do
    table.insert(cmd, a)
  end

  core.add_thread(function()
    local ok, proc = pcall(process.start, cmd, {
      stderr = process.REDIRECT_STDOUT,
    })

    if not ok or not proc then
      log("Failed to spawn wakatime-cli: " .. tostring(proc))
      if on_exit then on_exit(-1, tostring(proc)) end
      return
    end

    if on_spawn then
      on_spawn()
    end

    local output = {}
    while true do
      local running = false
      local r_ok, r_val = pcall(function() return proc:running() end)
      if r_ok then running = r_val end

      local read_ok, chunk = pcall(function() return proc:read_stdout(4096) end)
      if read_ok and chunk and #chunk > 0 then
        table.insert(output, chunk)
      end

      if not running then break end
      coroutine.yield(0.1)
    end

    -- Drain trailing stdout safely
    for _ = 1, 4 do
      local read_ok, tail = pcall(function() return proc:read_stdout(4096) end)
      if not read_ok or not tail or #tail == 0 then break end
      table.insert(output, tail)
    end

    local code = -1
    local c_ok, c_val = pcall(function() return proc:returncode() end)
    if c_ok and type(c_val) == "number" then
      code = c_val
    end

    local text = trim(table.concat(output))
    if code ~= 0 then
      log("CLI exited with code " .. tostring(code) .. (text ~= "" and (": " .. text) or ""))
    end

    if on_exit then
      on_exit(code, text)
    end
  end)
end

local function normalize_doc_path(doc)
  if not doc then return nil end
  local path = doc.abs_filename or doc.filename
  path = trim(path or "")
  if path == "" then return nil end

  if core.project_dir and not path:match("^/") and not path:match("^%a:[/\\]") then
    local sep = is_windows() and "\\" or "/"
    path = core.project_dir .. sep .. path
  end
  return path
end

local function current_line(doc)
  if not doc or not doc.get_selection then return nil end
  local ok, line = pcall(function()
    local l = select(1, doc:get_selection())
    return l
  end)
  if ok and type(line) == "number" then
    return line
  end
  return nil
end

local function should_send(abs_path, is_write)
  if state.shutting_down or not config.plugins.wakatime.enabled then return false end
  if not abs_path or abs_path == "" then return false end

  local now = os.time()
  local file_changed = (abs_path ~= state.last_file)
  local elapsed = now - state.last_sent

  return is_write or file_changed or (elapsed >= config.plugins.wakatime.heartbeat_interval)
end

local function append_auth_args(args)
  local key = trim(config.plugins.wakatime.api_key or "")
  if key ~= "" then
    table.insert(args, "--key")
    table.insert(args, key)
  end
  local url = trim(config.plugins.wakatime.api_url or "")
  if url ~= "" then
    table.insert(args, "--api-url")
    table.insert(args, url)
  end
end

local function send_heartbeat(doc, is_write)
  local abs_path = normalize_doc_path(doc)
  if not should_send(abs_path, is_write) then return end

  local line = current_line(doc)
  local args = {
    "--entity", abs_path,
    "--plugin", PLUGIN_AGENT,
  }

  if is_write then
    table.insert(args, "--write")
  end
  if line then
    table.insert(args, "--lineno")
    table.insert(args, tostring(line))
  end
  append_auth_args(args)

  log((is_write and "SAVE " or "PING ") .. abs_path)

  run_cli(args, function(code)
    if code ~= 0 and code == -1 and not state.missing_cli_warned then
      log("Heartbeat skipped: binary spawn failed")
    end
  end, function()
    -- Advance throttle state only once the process actually spawns
    state.last_file = abs_path
    state.last_sent = os.time()
  end)
end

local function refresh_today(force)
  if state.shutting_down or not config.plugins.wakatime.enabled or not config.plugins.wakatime.show_in_status then
    return
  end
  if state.in_flight_today then return end

  local now = os.time()
  if not force and (now - state.last_status_poll < config.plugins.wakatime.status_refresh_sec) then
    return
  end

  state.in_flight_today = true
  state.last_status_poll = now

  local args = { "--today" }
  append_auth_args(args)

  run_cli(args, function(code, text)
    state.in_flight_today = false
    if code == 0 then
      local formatted = sanitize_status_text(text)
      if formatted then
        state.today_text = formatted
        core.redraw = true
      end
    end
  end)
end

-- 1. Hook file saves
local orig_doc_save = Doc.save
function Doc:save(filename, abs_filename)
  local res = orig_doc_save(self, filename, abs_filename)
  send_heartbeat(self, true)
  return res
end

-- 2. Hook debounced text edits (Pragtical fires this on Doc, not DocView)
local orig_on_text_change = Doc.on_text_change
function Doc:on_text_change(type)
  if orig_on_text_change then
    orig_on_text_change(self, type)
  end
  local now = os.time()
  if now - state.last_edit_check < (config.plugins.wakatime.edit_debounce_sec or 2) then
    return
  end
  state.last_edit_check = now
  send_heartbeat(self, false)
end

-- 3. Hook active document changes & throttled status refresh
local orig_step = core.step
function core.step(...)
  local did_redraw = orig_step(...)
  if not state.shutting_down then
    local av = core.active_view
    if av and av.doc then
      local path = normalize_doc_path(av.doc)
      if path and path ~= state.last_file then
        send_heartbeat(av.doc, false)
      end
    end
    refresh_today(false)
  end
  return did_redraw
end

local orig_quit = core.quit
function core.quit(force, exit_code)
  state.shutting_down = true
  if orig_quit then
    return orig_quit(force, exit_code)
  end
end

-- 4. Status bar item
core.status_view:add_item({
  name = "wakatime:today",
  alignment = StatusView.Item.RIGHT,
  get_item = function()
    if not (config.plugins.wakatime.enabled and config.plugins.wakatime.show_in_status) then
      return {}
    end
    return { style.dim, style.font, state.today_text }
  end
})

-- 5. Commands
command.add(nil, {
  ["wakatime:set-api-key"] = function()
    core.command_view:enter("WakaTime API Key (saved to ~/.wakatime.cfg)", {
      submit = function(key)
        local cleaned = trim(key)
        if cleaned == "" then
          core.log("WakaTime API key unchanged (empty input).")
          return
        end
        config.plugins.wakatime.api_key = cleaned
        local ok, info = write_api_key_to_cfg(cleaned)
        if ok then
          core.log("WakaTime API key saved to %s", info)
        else
          core.log("Updated API key for session, but failed to save cfg: %s", tostring(info))
        end
      end,
    })
  end,

  ["wakatime:toggle-enabled"] = function()
    config.plugins.wakatime.enabled = not config.plugins.wakatime.enabled
    core.log("WakaTime tracking %s", config.plugins.wakatime.enabled and "enabled" or "disabled")
  end,

  ["wakatime:toggle-debug"] = function()
    config.plugins.wakatime.debug = not config.plugins.wakatime.debug
    core.log("WakaTime debug logging: %s", tostring(config.plugins.wakatime.debug))
  end,

  ["wakatime:refresh-today"] = function()
    refresh_today(true)
  end,
})
