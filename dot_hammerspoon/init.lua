-- ==============================================================================
-- Hammerspoon 配置入口
-- ==============================================================================
-- 入口文件只负责声明通用配置与编排加载模块，具体功能拆分在 modules/ 中。
-- 本机专属覆盖可放在 ~/.hammerspoon/local.lua（由 .gitignore 排除，不入库）。

-- 全局状态容器：持有所有 watcher / eventtap 引用，避免被 Lua GC 回收导致监听失效。
_G.HS = _G.HS or {}

local config = {
  -- 自动重载：~/.hammerspoon/ 下任意 .lua 文件变更（含 chezmoi apply）后自动生效
  autoReload = true,

  -- 通用输入法增强模块
  inputSource = {
    enabled = true,

    -- 本机输入源 ID（可通过 hs.keycodes.currentSourceID() 在控制台查看）
    englishSource = "com.apple.keylayout.ABC",
    chineseSource = "com.apple.inputmethod.SCIM.ITABC",

    -- Ctrl+Space 防抖瞬切中/英（免疫双 HID 键盘与通用控制导致的修饰键双发）
    -- 注意：需在「系统设置 → 键盘 → 键盘快捷键 → 输入法」中关闭自带的 ^Space
    enableCtrlSpace = true,

    -- 防抖时间（秒）：过滤 1~50ms 级别的重复触发，同时不影响正常连续切换
    debounceSec = 0.18,

    -- 切换时是否在屏幕中央弹出提示框（"ABC" / "拼"），默认关闭以免打扰
    showIndicator = false,
    indicatorDuration = 0.45,

    -- 按应用自动切换默认输入法（未列出的应用保持当前状态，不打断输入）
    autoSwitchByApp = true,
    appInputSources = {
      -- 终端与代码编辑器默认切英文
      ["net.kovidgoyal.kitty"] = "english",
      ["com.apple.Terminal"] = "english",
      ["com.googlecode.iterm2"] = "english",
      ["com.microsoft.VSCode"] = "english",

      -- 即时通讯软件默认切中文
      ["com.tencent.xinWeChat"] = "chinese",
      ["com.tencent.qq"] = "chinese",
      ["com.electron.lark"] = "chinese",
    },

    -- 调试开关：设为 true 时在 Hammerspoon Console 打印详细按键与切换日志
    debug = false,
  },

  -- 应用快速启动/多开模块
  appLauncher = {
    enabled = true,
    bindings = {
      -- Option+R 每次新开一个 kitty 窗口（替代 Windows 的 Meta+R 开终端）
      {
        mods = { "alt" },
        key = "r",
        bundleID = "net.kovidgoyal.kitty",
        mode = "new_window",
        newWindowMenu = { "Shell", "New OS Window" },
      },
    },
  },
}

-- 加载本机私有覆盖（可选，位于 ~/.hammerspoon/local.lua）
local localConfigPath = hs.configdir .. "/local.lua"
if hs.fs.attributes(localConfigPath) then
  local ok, localOverride = pcall(dofile, localConfigPath)
  if ok and type(localOverride) == "function" then
    localOverride(config)
  elseif not ok then
    hs.printf("[hammerspoon] 加载 local.lua 失败：%s", tostring(localOverride))
  end
end

_G.HS.config = config

-- 加载模块
if config.autoReload then
  _G.HS.reload = require("modules.reload").start()
end

if config.inputSource and config.inputSource.enabled then
  _G.HS.inputSource = require("modules.input_source").start(config.inputSource)
end

if config.appLauncher and config.appLauncher.enabled then
  _G.HS.appLauncher = require("modules.app_launcher").start(config.appLauncher)
end
