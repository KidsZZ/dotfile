# ==============================================================================
# Homebrew 环境初始化
# ==============================================================================
# 直接按平台常见路径定位 brew，不再用 $+commands[brew] 跳过：
# macOS 的 /etc/paths.d/homebrew 会把 /opt/homebrew/bin 附在 /usr/bin 之后，
# 若因此跳过 brew shellenv，Homebrew 安装的同名命令（如 rsync）无法覆盖系统版本。

typeset _dotfiles_brew_bin=""

if [[ -x /opt/homebrew/bin/brew ]]; then
  _dotfiles_brew_bin=/opt/homebrew/bin/brew
elif [[ -x /usr/local/bin/brew ]]; then
  _dotfiles_brew_bin=/usr/local/bin/brew
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  _dotfiles_brew_bin=/home/linuxbrew/.linuxbrew/bin/brew
elif [[ -x "$HOME/.linuxbrew/bin/brew" ]]; then
  _dotfiles_brew_bin="$HOME/.linuxbrew/bin/brew"
fi

if [[ -n "$_dotfiles_brew_bin" ]]; then
  # 显式传入 zsh 避免 brew shellenv 调用 ps 探测父进程，同时确保提前写入 FPATH 供 compinit 扫描。
  eval "$("$_dotfiles_brew_bin" shellenv zsh)"
fi

unset _dotfiles_brew_bin
