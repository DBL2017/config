local config = require("nvim-lsp.config")
local lsp = require("nvim-lsp.lsp")

local M = {}

function M.setup(opts)
    if not config.setup(opts) then
        return
    end
    -- 把配置模块合并后的同一份 options 交给 LSP 模块，使初始值和会话命令共享 copilot 开关。
    if not lsp.setup(config.options) then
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

    -- Enable 会附着现有及后续 buffer；Disable 只停止 Copilot LSP client。
    -- 两个命令都不执行账号认证，认证仍由 :Copilot auth 处理。
    vim.api.nvim_create_user_command("LspCopilotEnable", function()
        lsp.enable_copilot()
    end, { desc = "Enable Copilot for this Neovim session" })

    vim.api.nvim_create_user_command("LspCopilotDisable", function()
        lsp.disable_copilot()
    end, { desc = "Disable Copilot for this Neovim session" })

    vim.api.nvim_create_user_command("LspDetachAll", function()
        lsp.detach_all()
    end, {})

    vim.api.nvim_create_user_command("LspDetachOthers", function()
        lsp.detach_others()
    end, {})
    -- 自动命令：在 BufRead 或 BufNewFile 时自动附加 LSP
    if config.options.auto_attach then
        vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
            callback = function(args)
                lsp.attach_buffer(args.buf)
            end,
        })
    end

    if config.options.copilot then
        lsp.enable_copilot()
    end
end

return M
