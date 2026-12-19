# NVM 插件

NVM 的初始化分为登录环境层与交互插件层两部分：

- **登录环境层**（`~/.config/zsh/profile/30-nvm.zsh`）：不加载 `nvm.sh` 本体，直接按 `$NVM_DIR/alias/default` 静态解析默认 Node 版本并将其 `bin` 目录前置注入 `PATH`。因此登录终端、SSH 与非交互 `zsh -lc` 子进程均可零延迟直接调用 `node`、`npm`、`codex` 等默认版本下的命令。
- **交互插件层**（`~/.config/zsh/plugins/nvm/nvm.plugin.zsh`）：复用已注入的默认版本，仅在首次执行 `nvm` 或触发 `.nvmrc` 切换时按需加载 `nvm.sh` 与补全（若尚未配置 `default` 别名，则自动回退扫描各版本 `bin` 注册懒加载代理）。

进入包含 `.nvmrc` 的项目时会自动切换 Node 版本；版本未安装时执行：

```zsh
nvm install
```

可在 `~/.config/zsh/local-before.zsh` 中覆盖交互层配置：

```zsh
# 禁用延迟加载
typeset -g ZSH_NVM_LAZY=false

# 禁用 .nvmrc 自动切换
typeset -g ZSH_NVM_AUTO_USE=false

# 添加无法从 NVM bin 目录扫描到的额外触发命令
typeset -ga ZSH_NVM_LAZY_EXTRA_COMMANDS=(vim)
```
