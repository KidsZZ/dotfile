-- ==============================================================================
-- 配置热重载模块
-- ==============================================================================
-- 监听 ~/.hammerspoon/ 下的 .lua 文件变更（例如执行 chezmoi apply 后），
-- 自动重载 Hammerspoon 配置，避免每次手动点击 Reload Config。

local M = {}

function M.start()
  local configDir = hs.configdir .. "/"
  local state = {}

  state.watcher = hs.pathwatcher.new(configDir, function(files)
    for _, file in ipairs(files) do
      if file:sub(-4) == ".lua" then
        hs.reload()
        return
      end
    end
  end):start()

  return state
end

return M
