# 本机专属的非交互环境与 PATH 覆盖（复制为 local-profile.zsh 后生效，不加入 Git 跟踪）
# 适合放机器专属的 CUDA、工具链路径或非交互脚本也会用到的环境变量，例如：
#
# [[ -d /usr/local/cuda/bin ]] && path=(/usr/local/cuda/bin $path)
# export CUSTOM_PROXY="http://127.0.0.1:7890"
