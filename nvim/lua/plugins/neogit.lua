return {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    dependencies = {
        "nvim-lua/plenary.nvim", -- 必需依赖
        "sindrets/diffview.nvim", -- 可选依赖：提供 diffview 差异查看集成

        -- 菜单选择器只需安装一种。
        "nvim-telescope/telescope.nvim", -- 可选依赖：提供 Telescope 菜单选择集成
    },
    config = function()
        require("neogit").setup({
            -- 在垂直分屏中查看特定提交信息
            -- kind 可选值："replace"、"tab"、"split"、"split_above"、"split_above_all"、
            -- "split_below"、"split_below_all"、"vsplit"、"floating"、"floating_console"、"popup"、"auto"。
            commit_view = {
                kind = "vsplit",
                -- true：显示提交签名信息；false：不显示；未设置时根据 gpg 是否可用自动判断
                verify_commit = vim.fn.executable("gpg") == 1,
            },
            -- diff_viewer 可取 "diffview"、"codediff"、"diffbandit"；未设置时自动检测 diffview，再检测 codediff。
            diff_viewer = "diffview",
            -- 每项集成均支持 true（启用）、false（禁用）；nil 或未设置时根据对应插件是否存在自动检测。
            integrations = {
                -- 启用后使用 Telescope 代替 vim.ui.select 选择菜单，并支持多选等功能。
                telescope = true,
                -- Neogit 仅提供行内差异；如需传统差异视图，可使用 diffview。
                -- diffview 集成会启用差异弹窗。
                -- 需要安装 `sindrets/diffview.nvim`。
                diffview = true,

                -- 另一种差异查看器集成，需要安装 `esmuellert/codediff.nvim`。
                codediff = nil,

                -- 可选的差异查看器集成；启用后需将 diff_viewer 设为 "diffbandit"。
                -- diff_viewer 可取 "diffview"、"codediff"、"diffbandit"；未设置时自动检测 diffview，再检测 codediff。
                diffbandit = true,
            },
        })
    end,
}
