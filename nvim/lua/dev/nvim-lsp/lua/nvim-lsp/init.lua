local config = require("nvim-lsp.config")
local lsp = require("nvim-lsp.lsp")
local copilot = require("nvim-lsp.copilot")

local M = {}

function M.setup(opts)
    if not config.setup(opts) then
        return
    end
    -- 普通 LSP 与 Copilot 分别初始化，但共用 config.options 作为唯一配置状态。
    if not lsp.setup(config.options) then
        return
    end
    if not copilot.setup(config.options) then
        return
    end

    -- 注册命令
    vim.api.nvim_create_user_command("LspAttachBuffer", function()
        lsp.attach_buffer()
    end, {})

    vim.api.nvim_create_user_command("LspDetachBuffer", function()
        lsp.detach_current()
    end, {})

    vim.api.nvim_create_user_command("LspAttachAll", function()
        lsp.attach_all()
    end, {})

    vim.api.nvim_create_user_command("LspDetachAll", function()
        lsp.detach_all()
    end, {})

    vim.api.nvim_create_user_command("LspDetachOthers", function()
        lsp.detach_others()
    end, {})

    -- Copilot 命令直达 Copilot 模块；普通 LSP 的 attach/detach 命令不会管理 Copilot。
    -- Enable 会附着现有及后续 buffer；Disable 不会执行账号认证，认证仍由 :Copilot auth 处理。
    vim.api.nvim_create_user_command("LspCopilotEnable", function()
        copilot.enable_copilot()
    end, { desc = "Enable Copilot for this Neovim session" })

    vim.api.nvim_create_user_command("LspCopilotDisable", function()
        copilot.disable_copilot()
    end, { desc = "Disable Copilot for this Neovim session" })
    -- lsp.setup() 只根据 auto_attach 配置注册普通 LSP 的自动附着。
    -- Copilot 的初始启用由其独立模块处理，避免普通 LSP 模块持有 Copilot 状态。
    if config.options.copilot then
        copilot.enable_copilot()
    end
end

return M
