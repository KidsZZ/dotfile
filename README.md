# 个人dotfile配置仓库
该仓库为个人dotfile配置备份跟踪仓库，采用`chezmoi`进行自动部署

新电脑初始化:

1. clone 该仓库

```zsh
chezmoi init https://github.com/KidsZZ/dotfile.git
```
或 使用 **git** 进行 clone (注意chezmoi默认地址为`~/.local/share/chezmoi/`, 建议复制到该地址)

```zsh
git clone https://github.com/KidsZZ/dotfile.git ~/.local/share/chezmoi
```

2. 备份配置文件(推荐)

该脚本将当前配置文件备份到`~/.local/state/dotfiles-backups/dotfiles-YYYYMMDD-HHMMSS.tar.gz`, 并生成sha256校验文件
```zsh
./scripts/backup-dotfiles.zsh
```

3. 应用新的配置文件
```zsh
# 检查修改
chezmoi diff

# 确认应用
chezmoi apply
```

4. 备份恢复
```zsh
# 查看有哪些备份
ls -lt ~/.local/state/dotfiles-backups/

# 选择恢复
./scripts/restore-dotfiles.zsh ~/.local/state/dotfiles-backups/dotfiles-YYYYMMDD-HHMMSS.tar.gz
```
## zsh

Zsh 采用自行维护的三层模块化框架（兼容 macOS 与 Linux）：

1. **基础环境层**（`dot_zshenv` → `~/.zshenv`）：所有 Zsh 实例都会读取；仅放不涉及 PATH 顺序的纯环境变量（`XDG_*`、`CARGO_HOME`、`ZSH_CONFIG_HOME`、`ZSH_CACHE_DIR`），不调用外部命令。
2. **通用登录与 PATH 层**（`dot_zprofile` → `~/.zprofile`）：在 macOS `/etc/zprofile`（`path_helper`）之后执行，登录交互终端、`tmux`、SSH 与非交互 `zsh -lc` 全部生效；加载 `~/.config/zsh/profile/*.zsh` 负责 Homebrew、用户与交叉工具链 PATH、NVM 默认 Node `bin`、`EDITOR`/`VISUAL` 与 OrbStack 的确定性初始化。
3. **交互式终端专用层**（`dot_zshrc` → `~/.zshrc`）：仅交互式 Shell 加载（若遇未经过 `~/.zprofile` 的非登录交互终端会自动兜底加载一次 `~/.zprofile`），编排主题与插件开关。

`.config/zsh` 存放具体模块：

- `profile/`：通用环境与 PATH 模块（由 `~/.zprofile` 按数字前缀顺序加载）
- `lib/`：交互式核心配置（历史、选项、补全、快捷键、基础别名）
- `plugins/`：按需启用的交互式插件（补全、别名、工具包装函数）
- `themes/`：终端主题，其中 `powerlevel10k` 为引擎适配器
- `local-profile.zsh`（可选，`.gitignore` 排除）：本机专属的非交互环境与 PATH 覆盖（参考 `local-profile.example.zsh`）
- `local-before.zsh`：交互式插件加载前的公开选项覆盖（如 `ZSH_NVM_LAZY`、`zstyle`）
- `local-after.zsh`（可选，`.gitignore` 排除）：本机私密信息（如 API Key）与最终覆盖（参考 `local-after.example.zsh`）

`dot_p10k.zsh` 存放 p10k 配置文件，并手动关闭右侧显示。

## 外部依赖与字体

Powerlevel10k、`zsh-autosuggestions`、`zsh-syntax-highlighting` 以及 Meslo Nerd Font（`MesloLGSDZ Nerd Font` 与 `MesloLGSDZ Nerd Font Mono`）均由 chezmoi external 固定版本自动拉取：

- macOS 字体由 `private_Library/.chezmoiexternal.toml.tmpl` 以 `exact = false` 平铺安装至 `~/Library/Fonts/`（macOS CoreText 不递归扫描子目录；同时保留 `~/Library` 的 `0700` 权限，非 macOS 通过 `.chezmoiignore` 忽略），变更后由 `.chezmoiscripts/run_onchange_after_refresh-fonts.sh.tmpl` 自动刷新 `fontd`
- Linux 字体由 `.chezmoiexternal.toml.tmpl` 安装至 `~/.local/share/fonts/MesloNerdFont`，变更后由同一脚本自动执行 `fc-cache`

## hammerspoon

仅在 macOS 生效（非 macOS 平台通过 `.chezmoiignore` 自动忽略），采用与 Zsh 一致的模块化结构：

- `dot_hammerspoon/init.lua`：顶层配置入口，集中声明输入源、快捷键开关及应用默认输入法映射
- `dot_hammerspoon/modules/input_source.lua`：
  - `Ctrl+Space` 防抖瞬切中英文（兼容通用控制与双 HID 外设；需关闭系统设置中自带的 `^Space`）
  - 按前台应用自动切换默认输入法（终端/VS Code 切英文，聊天软件切中文）
- `dot_hammerspoon/modules/app_launcher.lua`：
  - `Option+R` 快速新开 kitty 窗口（可在 `init.lua` 中扩展其他应用快捷键及模式）
- `dot_hammerspoon/modules/reload.lua`：监听 `.lua` 文件变更自动重载（执行 `chezmoi apply` 后立即生效）
- `~/.hammerspoon/local.lua`（可选，已加入 `.gitignore`）：用于本机差异覆盖
