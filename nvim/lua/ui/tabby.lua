return {
    "DBL2017/tabby.nvim",
    -- 解决tabby高亮和主题colorscheme出现的竟态问题
    event = "VeryLazy",
    enabled = true,
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
        -- configs...
        local theme = {
            -- Also you can do this: fill = { fg='#f2e9de', bg='#907aa9', style='italic' }
            fill = "TabLineFill",
            head = "TabLine",
            current_tab = "TabLineSel",
            tab = "TabLine",
            win = "TabLine",
            current_win = "TabLineSel",
            tail = "TabLine",
        }
        require("tabby").setup({
            line = function(line)
                return {
                    {
                        { "  ", hl = theme.head },
                        -- line.sep('', theme.head, theme.fill),
                        line.sep(">", theme.head, theme.fill),
                    },
                    -- 优先展示buffer，其次展示tabs
                    line.bufs().foreach(function(buf, i, count)
                        if not vim.bo[buf.id].buflisted then
                            return {}
                        end
                        local bufname = ""
                        if vim.bo[buf.id].filetype == "codecompanion" then
                            bufname = string.format("%.32s", buf.name())
                        end
                        bufname = buf.is_changed() and bufname .. "[*]" or bufname
                        return {
                            line.sep(" ", theme.win, theme.fill),
                            buf.is_current() and "" or "",
                            buf.id,
                            buf.is_changed() and buf.name() .. "[*]" or buf.name(),
                            line.sep(" ", theme.win, theme.fill),
                            hl = buf.is_current() and theme.current_win or theme.win,
                            margin = " ",
                        }
                    end),
                    line.spacer(),
                    -- line.wins_in_tab(line.api.get_current_tab()).foreach(function(win)
                    --     return {
                    --         line.sep(" ", theme.win, theme.fill),
                    --         win.is_current() and "" or "",
                    --         win.tab().number(),
                    --         win.buf_name(),
                    --         line.sep(" ", theme.win, theme.fill),
                    --         hl = win.is_current() and theme.current_win or theme.win,
                    --         margin = " ",
                    --     }
                    -- end),
                    line.tabs().foreach(function(tab)
                        local hl = tab.is_current() and theme.current_tab or theme.tab
                        return {
                            line.sep(" ", hl, theme.fill),
                            tab.is_current() and "" or "",
                            tab.number(),
                            tab.name(),
                            tab.is_current() and "~" or "",
                            line.sep(" ", hl, theme.fill),
                            hl = hl,
                            margin = " ",
                        }
                    end),
                    {
                        line.sep("<", theme.head, theme.fill),
                        { "  ", hl = theme.head },
                    },
                    hl = theme.fill,
                }
            end,
            option = {
                buf_new_position = "next", -- first、next、last
            }, --  setup modules' option,
        })
    end,
}
