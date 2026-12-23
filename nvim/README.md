# 配置使用说明

## 环境准备

### 系统依赖与 Neovim

- Neovim 版本：v0.12.6，源码见 <https://github.com/neovim/neovim>。安装编译依赖并构建：

  ```sh
  sudo apt install -y build-essential curl git cmake unzip libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev
  make CMAKE_BUILD_TYPE=Release CMAKE_EXTRA_FLAGS="-DCMAKE_INSTALL_PREFIX=$HOME/usr"; make install
  ```

- `git` 用于 lazy.nvim 和 Git 插件（lazy.nvim 要求 Git 2.19 或更新版本）；`curl` 用于下载依赖。Tree-sitter parser 需要可用的 C 编译器（如 `gcc`、`clang` 或 `zig`），没有编译器时对应插件会被禁用。
- 将 Neovim 加入 PATH：在 `/etc/bash.bashrc` 中设置 `export PATH=/home/blduan/usr/bin:$PATH`，然后重新加载该文件。

### 语言运行时

#### Node.js 与 npm

使用 NVM 管理 Node.js，npm 和 npx 会随 Node.js 一起安装。不要再用 `sudo apt install nodejs` 混装。Ubuntu/Bash 下运行：

```bash
sudo apt update
sudo apt install -y curl ca-certificates

if ! command -v nvm >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"

nvm install --lts
nvm alias default 'lts/*'
```

验证 Node.js/npm/npx：

```bash
which node
which npm
node -v
npm -v
npx -v
```

`which node` 和 `which npm` 应指向 `$HOME/.nvm/versions/node/.../bin/`。WSL 会把 Windows PATH 加入 Linux PATH，需确认没有误用 Windows 上的 Node.js/npm。使用 NVM 时不要设置固定的 npm `prefix`，安装全局包不要加 `sudo`。

#### Python 3.12

使用 pyenv 安装 Python 3.12，不替换 Ubuntu 自带的系统 Python。前面的编译依赖已包含 pyenv 构建 Python 所需的开发库。

```bash
curl -fsSL https://pyenv.run | bash
```

把以下配置添加到 `~/.bashrc`（如果已存在，不要重复添加）：

```bash
export PYENV_ROOT="$HOME/.pyenv"
[[ -d "$PYENV_ROOT/bin" ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - bash)"
```

重新加载 Bash 配置，查看可用的 3.12 补丁版本，并选择最新版本替换 `3.12.X`：

```bash
source ~/.bashrc
pyenv install --list | grep -E '^[[:space:]]*3\.12\.[0-9]+$' | tail -n 5
pyenv install 3.12.X
pyenv global 3.12.X
python --version
python3.12 --version
```

`pyenv global` 只设置当前用户的默认 Python，不会替换 `/usr/bin/python3`。若只希望某个项目使用 3.12，可在项目目录运行 `pyenv local 3.12.X`。Python DAP 会优先使用当前工作目录下的 `venv/bin/python` 或 `.venv/bin/python`，否则回退到配置中的 `/usr/bin/python`；pyenv 不会修改这个系统路径。需要使用 pyenv 版本调试时，可在项目目录创建 `.venv`（`python3.12 -m venv .venv`）。

## 插件依赖

### Tree-sitter

运行 `./dependencies/download_dependencies.sh` 下载 Tree-sitter CLI。该脚本只下载 ZIP 文件，不会解压或配置 PATH；下载后需自行解压，并让 `tree-sitter` 可执行文件位于 PATH 中。`nvim-treesitter` 还会安装配置的语言 parser，parser 编译需要前述 C 编译器。

### Mason 自动安装的工具

配置会由 Mason 自动确保安装以下工具，不需要逐个使用系统包管理器安装：

- LSP：`clangd`、`cmake`、`pyright`、`lua_ls`、`bashls`、`ts_ls`、`vale_ls`、`yamlls`、`copilot`。
- 格式化和检查工具：`clang-format`、`beautysh`、`black`、`checkmake`、`cmakelang`、`cmakelint`、`codespell`、`jq`、`jsonlint`、`latexindent`、`markdownlint`、`shellcheck`、`stylua`、`yamllint`、`yamlfmt`、`prettier`、`xmlformatter`、`mbake`。
- Python 调试适配器：Mason 包 `python`（debugpy）。

其中 LSP 的自动启用已关闭；Mason 会负责安装，但安装成功不代表所有 server 都会自动启动。

将 Mason 安装的命令加入 PATH：

```sh
echo 'export PATH=/home/blduan/.local/share/nvim/mason/bin:$PATH' >> ~/.bashrc
source ~/.bashrc
```

### 按需安装的系统命令

这些命令不是由 Mason 管理，仅在使用相应功能时需要：

```sh
sudo apt install -y fzf ripgrep gdb tmux gpg universal-ctags
```

- `fzf`：`fzf-lua` 的选择器；`ripgrep` 提供 `rg`，用于 Telescope 的 live grep 和 CodeCompanion 的 grep 搜索。
- `gdb`：C/C++ DAP 调试器。远程调试配置还要求目标端运行 `gdbserver`。
- `tmux`：Neovim 与 tmux pane 之间的导航。
- `gpg`：Neogit 的提交签名验证。
- `universal-ctags`：Outline 的可选回退 provider。
- 系统剪贴板：配置启用了 `unnamedplus`。Linux 下按桌面环境安装 clipboard provider，例如 X11 使用 `xclip`，Wayland 使用 `wl-clipboard`。

### CodeCompanion 与 MCP

- CodeCompanion 的默认 CLI agent 是 `copilot`；`claude` 是可选替代。使用相应 agent 前需单独安装 CLI 并完成认证。
- MCPHub 插件通过 `npm install -g mcp-hub@latest` 安装 `mcp-hub`。CodeCompanion 默认 MCP server 使用 `npx`（filesystem、sequential-thinking）和 `node`（本地 `auth-fetch` server），需要 Node.js/npm 及网络访问。
- 其他已配置但非默认启用的 MCP server 可能需要 `mcp-remote`（Obsidian/Zotero）、`uvx`（Atlassian）或 `npx`（Tavily）。
- MCPHub 还会读取 `~/.config/mcphub/servers.json`；该文件若配置了其他 server，可能需要额外命令或运行环境。

## 首次启动 nvim

首次启动需要网络访问：lazy.nvim 会安装插件，Mason 会安装配置的 LSP、格式化、检查和调试工具，nvim-treesitter 会安装语言 parser。首次下载和编译可能需要等待；LSP 工具安装与自动启用是两回事，当前配置不会自动启用全部 LSP server。
