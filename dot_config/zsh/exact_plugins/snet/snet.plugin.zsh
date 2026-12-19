# ==============================================================================
# 临时代理包装命令
# ==============================================================================
# 按次为单条命令注入代理，避免全局污染当前 Shell 环境。
# 默认走 http://127.0.0.1:7890，可通过环境变量 CUSTOM_PROXY 覆盖。

function snet() {
  if (( $# == 0 )); then
    print -u2 -- "用法：snet <命令> [参数...]"
    return 1
  fi

  local default_proxy="http://127.0.0.1:7890"
  local target_proxy="${CUSTOM_PROXY:-$default_proxy}"

  # git 命令通过 -c 参数注入代理，其他命令通过单次环境变量注入。
  if [[ "$1" == "git" ]]; then
    git -c http.proxy="$target_proxy" -c https.proxy="$target_proxy" "${@:2}"
  else
    http_proxy="$target_proxy" \
    https_proxy="$target_proxy" \
    ftp_proxy="$target_proxy" \
    all_proxy="$target_proxy" \
      "$@"
  fi
}
