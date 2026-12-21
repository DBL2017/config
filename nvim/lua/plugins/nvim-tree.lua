-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
return {
    "nvim-tree/nvim-tree.lua",
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },
    -- 解决会话恢复后，NvimTreeToggle不可用的问题
    lazy = false,
    tag = "v1.18.0",
    config = function()
        local border_width = 2
        local function max_tree_width()
            return math.max(1, vim.o.columns - border_width)
        end
        local function min_tree_width()
            return math.min(40, max_tree_width())
        end
        -- 根据 showtabline 设置和标签页数量，计算顶部标签栏实际占用的行数
        local function visible_tabline_height()
            if vim.o.showtabline == 2 or (vim.o.showtabline == 1 and #vim.api.nvim_list_tabpages() > 1) then
                return 1
            end
            return 0
        end
        -- 从屏幕总行数中扣除标签栏、状态栏、命令行和边框占用，得到浮窗可用高度
        local function max_tree_height()
            local tabline_height = visible_tabline_height()
            local statusline_height = vim.o.laststatus > 0 and 1 or 0
            local border_height = 2 -- 上下边框各占一行

            return math.max(1, vim.o.lines - tabline_height - statusline_height - vim.o.cmdheight - border_height)
        end
        require("nvim-tree").setup({
            -- 激活buf时重新加载文件树
            reload_on_bufenter = true,

            -- 关闭文件树事件监控，每次打开时都强制刷新
            filesystem_watchers = {
                enable = false,
            },
            -- 光标在文件名的第一个字母
            hijack_cursor = true,
            select_prompts = true,

            sort = {
                -- Can be one of `"name"`, `"case_sensitive"`, `"modification_time"`, `"extension"`,
                -- sorter = "case_sensitive",
                sorter = function(nodes)
                    table.sort(nodes, function(a, b)
                        -- 目录优先
                        if a.type ~= b.type then
                            return a.type == "directory"
                        end
                        local name_a = a.name
                        local name_b = b.name

                        -- 提取开头数字
                        local num_a = tonumber(name_a:match("^(%d+)"))
                        local num_b = tonumber(name_b:match("^(%d+)"))

                        -- 两个都是数字开头
                        if num_a and num_b then
                            if num_a ~= num_b then
                                return num_a < num_b
                            end

                            return name_a:lower() < name_b:lower()
                        end

                        -- 都不是数字开头，按字母排序（忽略大小写）
                        return name_a:lower() < name_b:lower()
                    end)
                end,
            },
            view = {
                side = "left",
                -- 文件树的宽度，不设上限，避免右侧文件树无法展开
                width = {
                    min = min_tree_width,
                    max = max_tree_width,
                    padding = 1,
                },
                number = true,
                float = {
                    enable = true,
                    open_win_config = function()
                        local border_width = 2 -- 左右各一列边框
                        local width = math.min(40, math.max(1, vim.o.columns - border_width))
                        local tabline_height = visible_tabline_height()

                        return {
                            relative = "editor",
                            anchor = "NE",
                            -- 浮动窗口的初始宽度，最小是40
                            width = min_tree_width(),
                            -- 浮窗从标签栏下方开始，并限制在可用高度内
                            height = max_tree_height(),
                            row = tabline_height,
                            col = math.max(0, vim.o.columns - 1),
                            border = "rounded",
                            title = "File Tree",
                            title_pos = "center",
                        }
                    end,
                },
            },
            renderer = {
                group_empty = true,
                --[[ 浮动窗口显示全名 ]]
                full_name = true,
                hidden_display = "none",
                -- root_folder_label = ":p",
                highlight_git = "all",
                highlight_diagnostics = "all",
                highlight_opened_files = "all",
                highlight_modified = "all",
                highlight_bookmarks = "all",
                highlight_clipboard = "name",
                indent_markers = {
                    enable = true,
                    inline_arrows = true,
                    icons = {
                        corner = "└",
                        edge = "│",
                        item = "│",
                        bottom = "─",
                        none = " ",
                    },
                },
                --[[ 使用图标的前提是要修复相应字体中的图标，可以安装nerd-font ]]
                icons = {
                    --[[ git标志位置: after, before, signcolumn ]]
                    git_placement = "after",
                    modified_placement = "signcolumn",
                    hidden_placement = "after",
                    diagnostics_placement = "signcolumn",
                    bookmarks_placement = "signcolumn",
                    show = {
                        file = true,
                        folder = true,
                        folder_arrow = true,
                        git = true,
                        modified = true,
                        hidden = false,
                        diagnostics = true,
                        bookmarks = true,
                    },
                },
            },
            filters = {
                enable = true,
                git_ignored = false,
                dotfiles = false,
                git_clean = false,
                no_buffer = false,
                no_bookmark = false,
                custom = { ".swp", "*.o" },
                exclude = {},
            },

            update_focused_file = {
                -- 自动聚焦当前文件
                enable = true,
                update_root = {
                    -- 不更新根目录，此时可能会出现多级目录
                    enable = false,
                    ignore_list = {},
                },
                exclude = false,
            },

            git = {
                enable = false,
                show_on_dirs = true,
                show_on_open_dirs = true,
                disable_for_dirs = {},
                timeout = 400,
                cygwin_support = false,
            },
            tab = {
                sync = {
                    open = true,
                    close = true,
                    ignore = {},
                },
            },
            modified = {
                enable = true,
                show_on_dirs = true,
                show_on_open_dirs = true,
            },

            actions = {
                use_system_clipboard = true,
                change_dir = {
                    enable = true,
                    global = false,
                    restrict_above_cwd = false,
                },
                expand_all = {
                    max_folder_discovery = 300,
                    exclude = {},
                },
                file_popup = {
                    open_win_config = {
                        col = 1,
                        row = 1,
                        relative = "cursor",
                        border = "shadow",
                        style = "minimal",
                    },
                },
                open_file = {
                    --[[ 打开文件后不自动关闭 ]]
                    quit_on_open = false,
                    window_picker = {
                        enable = false,
                    },
                },
                remove_file = {
                    close_window = true,
                },
            },
        })
    end,
}
