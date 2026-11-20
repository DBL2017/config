return {
    {
        "numToStr/Comment.nvim",
        keys = {
            { "gc", mode = { "n", "x" }, desc = "按动作范围切换行注释" },
            { "gb", mode = { "n", "x" }, desc = "按动作范围切换块注释" },
            { "gcc", mode = { "n", "x" }, desc = "当前行注释" },
            { "gbc", mode = { "n", "x" }, desc = "当前行块注释" },
            { "gbO", mode = { "n", "x" }, desc = "在上一行添加注释" },
            { "gbo", mode = { "n", "x" }, desc = "在下一行添加注释" },
            { "gbA", mode = { "n", "x" }, desc = "在行尾添加注释" },
        },
        config = function()
            require("Comment").setup({
                ---Add a space b/w comment and the line
                padding = true,
                ---Whether the cursor should stay at its position
                sticky = true,
                ---Lines to be ignored while (un)comment
                ignore = nil,
                ---LHS of toggle mappings in NORMAL mode
                toggler = {
                    ---Line-comment toggle keymap
                    line = "gcc",
                    ---Block-comment toggle keymap
                    block = "gbc",
                },
                ---LHS of operator-pending mappings in NORMAL and VISUAL mode
                opleader = {
                    ---Line-comment keymap
                    line = "gc",
                    ---Block-comment keymap
                    block = "gb",
                },
                ---LHS of extra mappings
                extra = {
                    ---Add comment on the line above
                    above = "gcO",
                    ---Add comment on the line below
                    below = "gco",
                    ---Add comment at the end of line
                    eol = "gcA",
                },
                ---Enable keybindings
                ---NOTE: If given `false` then the plugin won't create any mappings
                mappings = {
                    ---Operator-pending mapping; `gcc` `gbc` `gc[count]{motion}` `gb[count]{motion}`
                    basic = true,
                    ---Extra mapping; `gco`, `gcO`, `gcA`
                    extra = true,
                    ---Extended mapping; `g>` `g<` `g>[count]{motion}` `g<[count]{motion}`
                    extended = false,
                },
                ---Function to call before (un)comment
                pre_hook = nil,
                ---Function to call after (un)comment
                post_hook = nil,
            })

            require("Comment.ft")
                .set({
                    "c",
                    "c++",
                    "javascript",
                }, {
                    "// %s",
                    "/* %s */",
                })
                .set({
                    "lua",
                }, {
                    "-- %s",
                    "--[[%s]]",
                })
                .set({ "sh" }, { "# %s" })
        end,
    },
}
