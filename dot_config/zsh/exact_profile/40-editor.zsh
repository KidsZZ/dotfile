# ==============================================================================
# 默认编辑器检测
# ==============================================================================
# 依赖前面的 Homebrew 与用户级 PATH 已就绪，优先选择 Neovim，其次回退到 Vim。

if (( $+commands[nvim] )); then
  export EDITOR='nvim'
  export VISUAL='nvim'
elif (( $+commands[vim] )); then
  export EDITOR='vim'
  export VISUAL='vim'
fi
