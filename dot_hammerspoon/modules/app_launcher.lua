-- ==============================================================================
-- 应用快速启动 / 多开模块
-- ==============================================================================
-- 支持三种模式（通过 binding.mode 配置）：
--   - "new_window"：每次触发都新开一个窗口（适合终端多开）
--   - "toggle"：未在前台时拉起/聚焦，已在前台时隐藏
--   - "focus"（默认）：仅拉起并聚焦

local M = {}

local function openNewWindow(binding)
  local app = hs.application.get(binding.bundleID)
  if not app then
    hs.application.launchOrFocusByBundleID(binding.bundleID)
    return
  end

  if app:isHidden() then
    app:unhide()
  end
  app:activate()

  -- 优先通过应用菜单新建窗口（保持单实例、不产生多个程序坞图标）
  if binding.newWindowMenu and app:selectMenuItem(binding.newWindowMenu) then
    return
  end

  -- 兜底：强制以新实例打开
  hs.task.new("/usr/bin/open", nil, { "-nb", binding.bundleID }):start()
end

local function launchOrToggle(binding, toggle)
  local app = hs.application.get(binding.bundleID)

  if app and app:isFrontmost() then
    local win = app:mainWindow()
    if toggle and win and win:isVisible() then
      app:hide()
      return
    end
  end

  if app then
    if app:isHidden() then
      app:unhide()
    end
    app:activate()
    if #app:allWindows() == 0 then
      hs.application.launchOrFocusByBundleID(binding.bundleID)
    end
  else
    hs.application.launchOrFocusByBundleID(binding.bundleID)
  end
end

local function handleBinding(binding)
  local mode = binding.mode or "focus"
  if mode == "new_window" then
    openNewWindow(binding)
  elseif mode == "toggle" then
    launchOrToggle(binding, true)
  else
    launchOrToggle(binding, false)
  end
end

function M.start(cfg)
  local state = {
    hotkeys = {},
  }

  local bindings = cfg and cfg.bindings or {}
  for _, binding in ipairs(bindings) do
    if binding.mods and binding.key and binding.bundleID then
      local hk = hs.hotkey.bind(binding.mods, binding.key, function()
        handleBinding(binding)
      end)
      table.insert(state.hotkeys, hk)
    end
  end

  return state
end

return M
