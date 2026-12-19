# ==============================================================================
# 交互式插件加载前的公开配置
# ==============================================================================
# 通用环境变量与 PATH（如 CARGO_HOME、Homebrew、交叉工具链、NVM 默认 Node）
# 已统一迁移至 ~/.zshenv 和 ~/.zprofile（profile/*.zsh）。
# 本文件仅用于声明交互式插件的启动前覆盖项，例如：
#   typeset -g ZSH_NVM_LAZY=false
#   typeset -g ZSH_NVM_AUTO_USE=false
#   typeset -g ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
#   zstyle ':dotfiles:plugins:eza' icons 'no'
