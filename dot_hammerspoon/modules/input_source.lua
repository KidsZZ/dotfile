-- ==============================================================================
-- 通用输入法增强模块
-- ==============================================================================
-- 按前台应用自动切换默认输入法（终端/编辑器切英文、聊天软件切中文）

local M = {}

function M.start(cfg)
  local englishSource = cfg.englishSource or "com.apple.keylayout.ABC"
  local chineseSource = cfg.chineseSource or "com.apple.inputmethod.SCIM.ITABC"

  local state = {}

  local function logDebug(fmt, ...)
    if cfg.debug then
      hs.printf("[input_source] " .. fmt, ...)
    end
  end

  local function selectSource(targetSource)
    if hs.keycodes.currentSourceID() == targetSource then
      return false
    end
    local ok = hs.keycodes.currentSourceID(targetSource)
    logDebug("switch -> %s (ok=%s)", targetSource, tostring(ok))
    return ok
  end

  -- 按前台应用自动切换输入法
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
        selectSource(target)
      end)
    end):start()
  end

  return state
end

return M
