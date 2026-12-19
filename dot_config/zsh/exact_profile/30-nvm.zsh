# ==============================================================================
# NVM 默认 Node 路径静态注入
# ==============================================================================
# 不加载较慢的 nvm.sh，仅通过纯 Zsh 解析 $NVM_DIR/alias/default 并将默认版本 bin
# 前置到 PATH，确保非交互式登录 Shell（zsh -lc）与子进程也能直接调用 node/npm/全局 CLI。
# 交互式的 nvm 懒加载、补全与 .nvmrc 自动切换由 plugins/nvm 负责。

if [[ -z "${NVM_DIR-}" ]]; then
  if [[ -s "$HOME/.nvm/nvm.sh" ]]; then
    export NVM_DIR="$HOME/.nvm"
  elif [[ -s "${XDG_CONFIG_HOME:-$HOME/.config}/nvm/nvm.sh" ]]; then
    export NVM_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvm"
  elif [[ -n "${HOMEBREW_PREFIX-}" && -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ]]; then
    export NVM_DIR="$HOMEBREW_PREFIX/opt/nvm"
  fi
fi

[[ -n "${NVM_DIR-}" && -s "$NVM_DIR/nvm.sh" ]] || return 0

function _dotfiles_nvm_use_default_bin() {
  setopt local_options numeric_glob_sort

  local target="default"
  local alias_file raw_line next_target
  local -a seen_aliases candidate_dirs

  # 按 NVM 别名链规则逐层解析（例如 default -> lts/* -> lts/jod -> 22）。
  while true; do
    alias_file="$NVM_DIR/alias/$target"
    [[ -f "$alias_file" && -r "$alias_file" ]] || break

    seen_aliases+=("$target")
    next_target=""
    while IFS= read -r raw_line || [[ -n "$raw_line" ]]; do
      raw_line="${raw_line%%\#*}"
      raw_line="${raw_line//[[:space:]]/}"
      if [[ -n "$raw_line" ]]; then
        next_target="$raw_line"
        break
      fi
    done < "$alias_file"

    [[ -n "$next_target" ]] || break
    (( ${seen_aliases[(Ie)$next_target]} )) && return 1
    target="$next_target"
  done

  [[ "$target" == "default" ]] && return 1
  [[ "$target" == "system" ]] && return 0

  if [[ "$target" == "node" || "$target" == "stable" ]]; then
    candidate_dirs=(
      "$NVM_DIR"/versions/node/v[0-9]*(N-/On)
      "$NVM_DIR"/v[0-9]*(N-/On)
    )
  else
    local version_prefix="${target#v}"
    version_prefix="${version_prefix%.}"
    [[ "$version_prefix" == [0-9]* ]] || return 1

    candidate_dirs=(
      "$NVM_DIR"/versions/node/v"${version_prefix}"(N-/On)
      "$NVM_DIR"/versions/node/v"${version_prefix}".*(N-/On)
      "$NVM_DIR"/v"${version_prefix}"(N-/On)
      "$NVM_DIR"/v"${version_prefix}".*(N-/On)
    )
  fi

  local version_dir
  for version_dir in "${candidate_dirs[@]}"; do
    if [[ -x "$version_dir/bin/node" ]]; then
      path=("$version_dir/bin" $path)
      export NVM_BIN="$version_dir/bin"
      [[ -d "$version_dir/include/node" ]] && export NVM_INC="$version_dir/include/node"
      return 0
    fi
  done

  return 1
}

_dotfiles_nvm_use_default_bin
unfunction _dotfiles_nvm_use_default_bin
