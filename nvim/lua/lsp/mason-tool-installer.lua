-- 该插件用于配置要安装非lsp server的其他工具
return {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = {
        "williamboman/mason.nvim",
    },
    -- 主要问题是启动时序错配。`nvim/lua/lsp/mason-tool-installer.lua:8` 将插件延迟到 `VeryLazy` 才加载，但锁定版本的插件只在 `VimEnter` 回调中调用 `run_on_start()`。`VeryLazy` 在 `VimEnter` 自动命令处理后触发，因此插件加载时启动钩子已错过
    event = "VimEnter",
    config = function()
        require("mason-tool-installer").setup({
            -- a list of all tools you want to ensure are installed upon
            -- start
            ensure_installed = {
                "clang-format",
                "beautysh",
                "black",
                "checkmake",
                "cmakelang",
                "cmakelint",
                "codespell",
                "jq",
                "jsonlint",
                "latexindent",
                "markdownlint",
                "shellcheck",
                "stylua",
                "yamllint",
                "yamlfmt",
                "prettier",
                "xmlformatter",
                "mbake",
                -- "lua_ls",
            },

            -- if set to true this will check each tool for updates. If updates
            -- are available the tool will be updated. This setting does not
            -- affect :MasonToolsUpdate or :MasonToolsInstall.
            -- Default: false
            auto_update = true,

            -- automatically install / update on startup. If set to false nothing
            -- will happen on startup. You can use :MasonToolsInstall or
            -- :MasonToolsUpdate to install tools and check for updates.
            -- Default: true
            run_on_start = true,

            -- set a delay (in ms) before the installation starts. This is only
            -- effective if run_on_start is set to true.
            -- e.g.: 5000 = 5 second delay, 10000 = 10 second delay, etc...
            -- Default: 0
            start_delay = 3000, -- 3 second delay

            -- Only attempt to install if 'debounce_hours' number of hours has
            -- elapsed since the last time Neovim was started. This stores a
            -- timestamp in a file named stdpath('data')/mason-tool-installer-debounce.
            -- This is only relevant when you are using 'run_on_start'. It has no
            -- effect when running manually via ':MasonToolsInstall' etc....
            -- Default: nil
            -- debounce_hours = 5, -- at least 5 hours between attempts to install/update
            debounce_hours = 24 * 30,
        })
    end,
}
