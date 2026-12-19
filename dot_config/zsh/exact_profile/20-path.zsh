# ==============================================================================
# 用户级命令、交叉编译工具链与系统管理目录 PATH
# ==============================================================================
# 本模块在 10-brew.zsh 之后执行，因此用户级目录优先级高于 Homebrew 与系统目录。

typeset -a _dotfiles_user_bin_candidates=(
  "$HOME/.local/bin"
  "$HOME/bin"
  "${CARGO_HOME:-$HOME/.cargo}/bin"
  /opt/toolchains/x86_64-linux-musl-cross/bin
  /opt/toolchains/aarch64-linux-musl-cross/bin
  /opt/toolchains/riscv64-linux-musl-cross/bin
  /opt/toolchains/loongarch64-linux-musl-cross/bin
)

typeset -a _dotfiles_user_bin_dirs=()
typeset _dotfiles_bin_dir
for _dotfiles_bin_dir in "${_dotfiles_user_bin_candidates[@]}"; do
  [[ -d "$_dotfiles_bin_dir" ]] && _dotfiles_user_bin_dirs+=("$_dotfiles_bin_dir")
done
(( ${#_dotfiles_user_bin_dirs[@]} > 0 )) && path=("${_dotfiles_user_bin_dirs[@]}" $path)

typeset -a _dotfiles_system_admin_dirs=()
for _dotfiles_bin_dir in /usr/local/sbin /usr/sbin /sbin; do
  [[ -d "$_dotfiles_bin_dir" ]] && _dotfiles_system_admin_dirs+=("$_dotfiles_bin_dir")
done
(( ${#_dotfiles_system_admin_dirs[@]} > 0 )) && path+=("${_dotfiles_system_admin_dirs[@]}")

unset _dotfiles_bin_dir _dotfiles_user_bin_candidates _dotfiles_user_bin_dirs _dotfiles_system_admin_dirs
