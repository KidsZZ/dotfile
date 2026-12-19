# ==============================================================================
# OrbStack 命令行工具与补全路径
# ==============================================================================
# 仅在本机安装了 OrbStack 时接入其 bin 与 Zsh 补全目录；
# 非 macOS 或未安装的机器静默跳过，避免污染 ~/.zprofile 入口文件。

if [[ -r "$HOME/.orbstack/shell/init.zsh" ]]; then
  source "$HOME/.orbstack/shell/init.zsh"
  export FPATH
fi
