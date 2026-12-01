# nvim-lsp

## 说明

这是一个自定义 Neovim LSP 配置，支持自动附着、手动附着和按会话启停 Copilot。

## 模块职责

- `config.lua`：保存默认选项并配置 Neovim 的全局 LSP 行为。
- `init.lua`：初始化模块并注册用户命令；Copilot 命令直接调用 `copilot.lua`。
- `lsp_server.lua`：集中维护所有 server 配置（包括 Copilot），并提供共享的 client 启动、复用和分类逻辑。
- `lsp.lua`：只管理普通语言服务器；其 attach、stop、detach 操作不处理 Copilot client。
- `copilot.lua`：独立管理 Copilot 的会话开关、现有 buffer 附着和后续 `FileType` 自动附着。

`lsp.lua` 与 `copilot.lua` 都依赖 `lsp_server.lua`；`lsp_server.lua` 不依赖这两个上层模块，避免循环依赖。
