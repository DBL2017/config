# 配置使用说明

## 前置依赖

1. neovim版本：v0.12.6，<https://github.com/neovim/neovim.git>，`make CMAKE_BUILD_TYPE=Release CMAKE_EXTRA_FLAGS="-DCMAKE_INSTALL_PREFIX=$HOME/usr";make install`
2. 在/etc/bash.bashrc设置`export PATH=/home/blduan/usr/bin:$PATH`，然后`source /etc/bash.bashrc`
3. nodejs和npm，安装方式见notes
4. python3.12.X版本，安装方式见notes
5. 插件依赖：`sudo apt install -y build-essential curl git cmake libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev`
6. 使用./dependencies/download_dependencies.sh安装tree-sitter
7. `echo 'export PATH=/home/blduan/.local/share/nvim/mason/bin:$PATH' >> ~/.bashrc; source ~/.bashrc`
8. 安装ctags：`sudo apt install universal-ctags`

## 启动nvim

1. 启动nvim后会先自动安装插件，其次会安装Lsp工具，最后会安装Treesitter工具，安心等待即可
