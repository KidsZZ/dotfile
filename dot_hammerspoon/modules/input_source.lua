-- ==============================================================================
-- 通用输入法增强模块
-- ==============================================================================
-- 在 macOS WindowServer (CGEvent) 汇聚层统一处理输入法切换：
--   1. Ctrl+Space 防抖瞬切（兼容自带键盘、蓝牙/USB 键盘及通用控制流转键盘）
--   2. 按前台应用自动切换默认输入法（终端/编辑器切英文、聊天软件切中文）
--   3. 休眠唤醒与定时保活，防止系统超时静默关闭 eventtap

local M = {}

local KEYCODE_SPACE = 49

local INDICATOR_STYLE = {
  strokeWidth = 0,
  fillColor = { white = 0.1, alpha = 0.82 },
  textColor = { white = 0.96, alpha = 1 },
  textSize = 20,
  radius = 10,
  padding = 14,
  atScreenEdge = 0,
  fadeInDuration = 0.05,
  fadeOutDuration = 0.15,
}

function M.start(cfg)
  local englishSource = cfg.englishSource or "com.apple.keylayout.ABC"
  local chineseSource = cfg.chineseSource or "com.apple.inputmethod.SCIM.ITABC"
  local debounceSec = cfg.debounceSec or 0.18
  local indicatorDuration = cfg.indicatorDuration or 0.45

  local state = {}
  local lastSwitchAt = 0
  local swallowNextSpaceUp = false
  local indicatorUUID = nil

  local function logDebug(fmt, ...)
    if cfg.debug then
      hs.printf("[input_source] " .. fmt, ...)
    end
  end

  local function showIndicator(label)
    if not cfg.showIndicator then
      return
    end
    if indicatorUUID then
      hs.alert.closeSpecific(indicatorUUID, 0)
      indicatorUUID = nil
    end
    local screen = hs.screen.mainScreen()
    indicatorUUID = hs.alert.show(label, INDICATOR_STYLE, screen, indicatorDuration)
  end

  local function selectSource(targetSource, showHint)
    if hs.keycodes.currentSourceID() == targetSource then
      return false
    end
    local ok = hs.keycodes.currentSourceID(targetSource)
    logDebug("switch -> %s (ok=%s)", targetSource, tostring(ok))
    if ok and showHint then
      showIndicator(targetSource == englishSource and "ABC" or "拼")
    end
    return ok
  end

  local function scheduleToggle(reason)
    local now = hs.timer.secondsSinceEpoch()
    if (now - lastSwitchAt) < debounceSec then
      logDebug("debounced %s (dt=%.3fs)", reason, now - lastSwitchAt)
      return false
    end
    lastSwitchAt = now

    -- 异步执行 TIS 切换，避免在 CGEventTap 回调中同步阻塞导致系统判定事件钩子超时。
    hs.timer.doAfter(0, function()
      local current = hs.keycodes.currentSourceID()
      local target = (current == englishSource) and chineseSource or englishSource
      logDebug("toggle (%s): %s -> %s", reason, tostring(current), target)
      selectSource(target, true)
    end)
    return true
  end

  -- 1. Ctrl+Space 事件拦截（只认 Space keyDown，天然免疫双 HID 修饰键 flagsChanged 双发）
  if cfg.enableCtrlSpace then
    local types = hs.eventtap.event.types
    local props = hs.eventtap.event.properties

    state.keyTap = hs.eventtap.new({ types.keyDown, types.keyUp }, function(e)
      if e:getKeyCode() ~= KEYCODE_SPACE then
        return false
      end

      local eventType = e:getType()
      if eventType == types.keyUp then
        if swallowNextSpaceUp then
          swallowNextSpaceUp = false
          return true
        end
        return false
      end

      local flags = e:getFlags()
      local onlyCtrl = flags.ctrl and not flags.cmd and not flags.alt and not flags.shift and not flags.fn
      if not onlyCtrl then
        return false
      end

      swallowNextSpaceUp = true
      if e:getProperty(props.keyboardEventAutorepeat) == 0 then
        scheduleToggle("ctrl+space")
      end
      return true
    end):start()
  end

  -- 2. 按前台应用自动切换输入法
  if cfg.autoSwitchByApp and cfg.appInputSources then
    state.appWatcher = hs.application.watcher.new(function(_, eventType, app)
      if eventType ~= hs.application.watcher.activated or not app then
        return
      end

      local bundleID = app:bundleID()
      local desired = bundleID and cfg.appInputSources[bundleID]
      if not desired then
        return
      end

      local target = (desired == "english") and englishSource
        or (desired == "chinese") and chineseSource
        or desired

      hs.timer.doAfter(0.05, function()
        selectSource(target, false)
      end)
    end):start()
  end

  -- 3. 事件钩子保活：休眠唤醒 / 解锁 / 定时巡检，防止系统偶发停用 eventtap
  local function ensureTapsEnabled()
    if state.keyTap and not state.keyTap:isEnabled() then
      state.keyTap:start()
      logDebug("re-enabled keyTap")
    end
  end

  state.caffeinateWatcher = hs.caffeinate.watcher.new(function(eventType)
    if eventType == hs.caffeinate.watcher.systemDidWake
      or eventType == hs.caffeinate.watcher.screensDidUnlock
      or eventType == hs.caffeinate.watcher.sessionDidBecomeActive
    then
      hs.timer.doAfter(1, ensureTapsEnabled)
    end
  end):start()

  state.keepAliveTimer = hs.timer.doEvery(30, ensureTapsEnabled)

  return state
end

return M
