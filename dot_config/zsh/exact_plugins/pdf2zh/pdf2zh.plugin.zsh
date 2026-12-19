# pdf2zh 未安装时不定义包装函数，保持插件静默且无副作用。
(( $+commands[pdf2zh] )) || return 0

# 密钥必须由未纳入 chezmoi 的 local-after.zsh 或系统秘密管理工具提供。
function pdf2zh() {
  if [[ -z "${DEEPSEEK_API_KEY-}" ]]; then
    print -u2 -- "[dotfiles] 未设置 DEEPSEEK_API_KEY，无法调用 pdf2zh 的 deepseek 服务"
    return 1
  fi

  # 默认走 deepseek-chat；需要换推理模型时用 DEEPSEEK_MODEL 覆盖。
  local model="${DEEPSEEK_MODEL:-deepseek-chat}"
  # 并发线程数，默认 4。
  local threads="${PDF2ZH_THREADS:-4}"

  # 显式注入环境变量后调用真正的 pdf2zh 可执行文件，避免污染当前 Shell。
  DEEPSEEK_API_KEY="$DEEPSEEK_API_KEY" \
  DEEPSEEK_MODEL="$model" \
    command pdf2zh --service deepseek --thread "$threads" "$@"
}
