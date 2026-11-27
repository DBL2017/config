return {
    "alexghergh/nvim-tmux-navigation",
    config = function()
        local nvim_tmux_nav = require("nvim-tmux-navigation")

        nvim_tmux_nav.setup({
            -- 当前tmux pane处于最大化状态时阻止切换
            disable_when_zoomed = true, -- defaults to false
        })
    end,
}
