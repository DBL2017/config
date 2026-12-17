return {
    "lewis6991/gitsigns.nvim",
    -- lazy.nvim 接受 Neovim 自动命令事件名（单个或列表）；任一事件发生时加载插件。
    event = {
        -- 读取已有文件前加载，便于尽早显示 Git 标记。
        "BufReadPre",
        -- 打开新文件时加载。
        "BufNewFile",
    },
    -- 插件加载后执行；当前在此处调用 Gitsigns 的 setup 注册配置。
    config = function()
        require("gitsigns").setup({
            -- 可配置的标记类型；text 设置符号，show_count=true 显示 hunk 数量。
            signs = {
                -- 新增行的标记；当前用“+”表示新增。
                add = { text = "+", show_count = true },
                -- 修改行的标记；当前用“~”表示修改。
                change = { text = "~", show_count = true },
                -- 行后有删除内容的标记；当前用“_”表示删除。
                delete = { text = "_", show_count = true },
                -- 文件开头有删除内容的标记；当前用“-”表示。
                topdelete = {
                    text = "-",
                    show_count = true,
                },
                -- 同一变更块既有修改也有删除时的标记；当前用“~”表示。
                changedelete = {
                    text = "*",
                    show_count = true,
                },
                -- 未跟踪文件的标记沿用默认符号，只启用数量显示。
                untracked = { show_count = true },
            },
            -- count_chars 未覆写，沿用 Gitsigns 默认计数字符。
            -- 布尔值；true/false 控制符号列标记，当前 true 表示显示（可用 :Gitsigns toggle_signs 切换）。
            signcolumn = true,
            -- 布尔值；当前 true 表示高亮变更行的行号（可用 :Gitsigns toggle_numhl 切换）。
            numhl = false,
            -- 布尔值；当前 false 表示不高亮整行背景（可用 :Gitsigns toggle_linehl 切换）。
            linehl = false,
            -- 布尔值；当前 true 表示光标所在行的符号列高亮。
            culhl = true,
            -- 布尔值；当前 true 表示高亮行内词级差异，需 diff_opts.internal=true（可用 :Gitsigns toggle_word_diff 切换）。
            word_diff = true,
            -- table；公开字段 enable/follow_files 均为布尔值，enable 未设置时默认为 true。
            watch_gitdir = {
                -- 布尔值；当前 true 表示文件被 git mv 移动后跟随更新缓冲区路径。
                follow_files = true,
            },
            -- 布尔值；当前 true 表示也为 Git 未跟踪文件附加 Gitsigns。
            attach_to_untracked = true,
            -- blame 在大型项目中开销较高，可能导致 Git CPU 占用过高。
            -- 布尔值；当前 false 表示不显示当前行 blame 注释（可用 :Gitsigns toggle_current_line_blame 切换）。
            current_line_blame = false,
            current_line_blame_opts = {
                -- 布尔值；当前 true 表示用虚拟文本显示 blame 注释。
                virt_text = true,
                -- 可选 eol/overlay/right_align；当前 eol 表示显示在行尾。
                virt_text_pos = "eol",
                -- 整数，单位毫秒；当前等待 5000ms（5 秒）后显示注释。
                delay = 5000,
                -- 布尔值；当前 true 表示 blame 时忽略空白差异。
                ignore_whitespace = true,
                -- 整数；数值越大虚拟文本优先级越高，当前为 100。
                virt_text_priority = 100,
                -- 布尔值；当前 true 表示仅在缓冲区获得焦点时显示注释。
                use_focus = true,
            },
            -- 可设字符串模板或格式化函数；模板支持 <abbrev_sha>、<orig_lnum>、<final_lnum>、
            -- <author>、<author_mail>、<author_time[:格式]>、<author_tz>、<committer>、
            -- <committer_mail>、<committer_time[:格式]>、<committer_tz>、<summary>、<previous>、<filename>；
            -- 时间格式遵循 os.date（另支持 %R）。当前显示短 SHA、作者、YYYY-MM-DD 日期和摘要。
            current_line_blame_formatter = "<abbrev_sha> <author>, <author_time:%Y-%m-%d> - <summary>",
            -- 数值；越大符号优先级越高，当前优先级为 6。
            sign_priority = 6,
            -- 数值，单位毫秒；当前将更新防抖时间设为 100ms。
            update_debounce = 100,
            -- 可设格式化函数或 nil；当前 nil 表示使用内置的 +新增、~修改、-删除格式。
            status_formatter = nil,
            -- 数值，单位行；文件超过 40000 行时不附加 Gitsigns。
            max_file_length = 40000,
            -- 可取 nvim_open_win 支持的浮动窗口选项。
            preview_config = {
                -- 标准边框样式或自定义边框表；当前 rounded 表示圆角边框。
                border = "rounded",
                -- 可选 minimal 或空字符串；当前 minimal 使用精简浮窗样式。
                style = "minimal",
                -- 可选 editor/win/cursor/mouse；当前 cursor 表示以光标为定位基准。
                relative = "cursor",
                -- 数值，表示相对基准的行偏移；当前 0 表示不作垂直偏移。
                row = 0,
                -- 数值，表示相对基准的列偏移；当前 1 表示向右偏移一列。
                col = 1,
            },

            -- :Gitsigns diffthis 的默认布局；统一模式在当前窗口显示，非统一模式使用 vimdiff 分屏。
            diffthis = {
                -- true 行内显示删除行；false 打开 vimdiff 分屏。当前 false。
                unified = false,
                -- aboveleft 上/左、belowright 下/右（相对当前窗口）；topleft 顶/最左、botright 底/最右；当前 belowright。
                -- 配合 diff_opts.vertical=true 时，belowright 表示在右侧打开。
                split = "topleft",
            },
            -- 配置 diff 算法、空白处理和默认分屏方向；linematch 需要 internal=true。
            diff_opts = {
                -- 可取 myers（默认算法）、minimal（更耗时以生成更小的 diff）、patience 或 histogram 算法。
                algorithm = "minimal",
                -- true 使用 Neovim 内置 xdiff；false 使用 Git 外部 diff。当前 true。
                internal = true,
                -- true 使用缩进启发式调整差异区块，false 关闭；当前 true。
                indent_heuristic = true,
                -- true 垂直分屏，false 水平分屏；作为 diffthis 的默认方向。当前 true。
                vertical = true,
                -- vim.diff 支持 false/true 或整数 N：false 关闭，true 匹配所有差异块，N 只匹配总行数不超过 N 的块。
                -- 需要 internal=true；true 不限范围，较大的差异块可能增加计算时间。当前 true。
                linematch = true,
                -- true 忽略空行变化，false 将其计入 diff；当前 false。
                ignore_blank_lines = false,
                -- true 忽略空白数量变化（但不忽略前导空白变化），false 纳入比较；当前 false。
                ignore_whitespace_change = false,
                -- true 忽略所有空白字符变化，false 纳入比较；当前 false。
                ignore_whitespace = false,
                -- true 忽略行尾空白变化，false 纳入比较；当前 false。
                ignore_whitespace_change_at_eol = false,
            },

            -- 函数，接收缓冲区编号；当前在缓冲区附加时加载并绑定集中定义的 gitsigns 键位。
            -- 可返回 false 阻止附加；当前实现成功绑定后不返回 false。
            on_attach = function(bufnr)
                -- 键位统一定义在 config/keymappings.lua 的 _G.set_gitsign_keymap。
                -- 直接 require 会重复执行 keymappings 的全局副作用，这里只做存在性检查：
                -- 若尚未加载则补一次 require，避免 "attempt to call a nil value
                -- (global 'set_gitsign_keymap')"（本插件在 BufReadPre 触发，
                -- 时序上可能早于 init.lua 里的 require("config.keymappings")）
                if not _G.set_gitsign_keymap then
                    pcall(require, "config.keymappings")
                end
                local set_keymap = _G.set_gitsign_keymap
                if set_keymap then
                    set_keymap(bufnr)
                else
                    vim.notify("config.keymappings 未加载，gitsigns 键位未绑定", vim.log.levels.WARN)
                end
            end,
        })
    end,
}
