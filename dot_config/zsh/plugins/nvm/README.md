# NVM 插件

插件默认延迟加载 `nvm.sh` 本体，但在启动时会直接按 `$NVM_DIR/alias/default` 解析当前默认 Node 版本，并将其 `bin` 目录前置注入 `PATH`（若未配置 `default` 别名，则回退扫描各版本 `bin` 目录注册懒加载代理）。因此当前终端及各类非交互子进程可直接调用 `node`、`npm`、`codex` 等默认版本下的命令，仅在执行 `nvm` 或触发 `.nvmrc` 切换时才真正加载 `nvm.sh`。

进入包含 `.nvmrc` 的项目时会自动切换 Node 版本；版本未安装时执行：

```zsh
nvm install
```

可在 `~/.config/zsh/local-before.zsh` 中覆盖配置：

```zsh
# 禁用延迟加载
typeset -g ZSH_NVM_LAZY=false

# 禁用 .nvmrc 自动切换
typeset -g ZSH_NVM_AUTO_USE=false

# 添加无法从 NVM bin 目录扫描到的额外触发命令
typeset -ga ZSH_NVM_LAZY_EXTRA_COMMANDS=(vim)
```
