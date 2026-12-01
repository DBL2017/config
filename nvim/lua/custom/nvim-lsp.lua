return {
    -- dir = "~/projects/nvim-lsp", -- 本地插件路径
    dir = vim.fn.stdpath("config") .. "/lua/dev/nvim-lsp", -- 本地自研插件路径
    dependencies = {
        "saghen/blink.cmp", -- 自动依赖 blink.cmp
    },
    event = "VeryLazy",
    -- 声明为 Lazy 命令触发器，确保首次执行时先加载并注册自研 nvim-lsp 命令。
    cmd = {
        "LspAttachAll",
        "LspAttachBuffer",
        "LspCopilotEnable",
        "LspCopilotDisable",
        "LspDetachAll",
        "LspDetachBuffer",
        "LspDetachOthers",
    },
    config = function()
        require("nvim-lsp").setup({
            auto_attach = false, -- 自动附加 LSP
            copilot = false,
        })
    end,
}
