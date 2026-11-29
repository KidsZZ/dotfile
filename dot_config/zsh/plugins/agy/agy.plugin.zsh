# agy 未安装时不定义包装函数，保持插件静默且无副作用。
(( $+commands[agy] )) || return 0

function agy() {
  # 仅清除 agy 子进程的 SSH 标记，保留当前 Shell 的 SSH 环境。
  # env 从 PATH 调用实际程序，避免递归调用同名函数；参数与退出码原样保留。
  command env -u SSH_CONNECTION -u SSH_CLIENT -u SSH_TTY agy "$@"
}
