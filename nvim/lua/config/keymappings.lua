----------------------------------------------------------Basic-------------------------------------------------------------
local custom_function = require("config.custom_function")
local platform = require("config.platform")

-- NOTE: 退出
vim.keymap.set(
    { "n", "v" },
    "<LocalLeader>q",
    "<cmd>q<CR>",
    { noremap = true, silent = true, desc = "关闭当前窗口" }
)

vim.keymap.set({ "n", "v" }, "<C-q>", "<cmd>q!<CR>", { noremap = true, silent = true, desc = "关闭当前窗口" })
vim.keymap.set(
    { "n", "v" },
    "<LocalLeader>qa",
    "<cmd>qa<CR>",
    { noremap = true, silent = true, desc = "退出所有窗口" }
)

-- NOTE: 保存
vim.keymap.set(
    { "n", "v" },
    "<LocalLeader>w",
    "<cmd>w<CR>",
    { noremap = true, silent = true, desc = "保存当前buffer" }
)
-- Normal / Visual 模式直接保存
vim.keymap.set({ "n", "v" }, "<C-s>", "<cmd>w<CR>", {
    noremap = true,
    silent = true,
    desc = "保存当前buffer",
})

-- Insert 模式先退出到 Normal 再保存
vim.keymap.set("i", "<C-s>", "<Esc><cmd>w<CR>", {
    noremap = true,
    silent = true,
    desc = "切换为Normal并保存当前buffer",
})

-- NOTE: 查找
-- 自动将查找到的字符串设置到屏幕中央
vim.keymap.set("n", "n", "nzz", { noremap = true, silent = true, desc = "查找并自动跳转屏幕中间" })
vim.keymap.set("n", "N", "Nzz", { noremap = true, silent = true, desc = "查找并自动跳转屏幕中间" })

-- 将单行内选中的字符串当作文件打开
vim.keymap.set(
    "v",
    "<LocalLeader>of",
    custom_function.open_selected_file,
    { noremap = true, silent = true, desc = "打开文件" }
)

-- NOTE: 自定义复制
-- 扩展复制
vim.keymap.set({ "n", "x" }, "<LocalLeader>yy", function()
    custom_function.copy_with_metadata(0)
end, {
    noremap = true,
    silent = true,
    desc = "复制（含文件名和行号）",
})
vim.keymap.set({ "n", "x" }, "<LocalLeader>yr", function()
    custom_function.copy_with_metadata(2)
end, {
    noremap = true,
    silent = true,
    desc = "复制（含相对项目路径和行号）",
})
vim.keymap.set({ "n", "x" }, "<LocalLeader>yf", function()
    custom_function.copy_with_metadata(1)
end, {
    noremap = true,
    silent = true,
    desc = "复制（含完整路径和行号）",
})
-- 获取当前文件所在的路径名
vim.keymap.set("n", "<LocalLeader>yp", custom_function.copy_current_filepath, {
    noremap = true,
    silent = true,
    desc = "仅复制当前文件路径",
})
-- 拷贝当前行的commit sha
vim.keymap.set("n", "<LocalLeader>yc", custom_function.get_line_commit, {
    noremap = true,
    silent = true,
    desc = "获取当前行的提交 SHA",
})

-- NOTE: 代码Blame
-- 查看当前行对应的commit信息
vim.keymap.set("n", "<LocalLeader>gc", custom_function.show_line_commit, {
    noremap = true,
    silent = true,
    desc = "查看当前行的提交信息",
})

-- 对比当前行的commit与当前buffer的文件差异
vim.keymap.set("n", "<LocalLeader>gd", custom_function.git_diff_with_commit_sha, {
    noremap = true,
    silent = true,
    desc = "对比当前行与git commit的差异",
})

-- 在当前行之后插入 Git 提交模板
vim.keymap.set("n", "<LocalLeader>gt", function()
    if vim.bo.filetype ~= "gitcommit" then
        vim.notify("Git 模板快捷键仅适用于 gitcommit 文件类型", vim.log.levels.WARN)
        return
    end

    local template_path = vim.fs.joinpath(vim.fn.stdpath("config"), "templates", "git")
    if vim.fn.filereadable(template_path) ~= 1 then
        vim.notify("Git 提交模板不存在或不可读: " .. template_path, vim.log.levels.ERROR)
        return
    end

    local template_lines = vim.fn.readfile(template_path)
    local row = vim.api.nvim_win_get_cursor(0)[1]
    vim.api.nvim_buf_set_lines(0, row, row, false, template_lines)
end, {
    noremap = true,
    silent = true,
    desc = "在下一行插入 Git 提交模板",
})

-- NOTE: 时间
-- 普通模式下在当前位置插入时间
vim.keymap.set("n", "<LocalLeader>ta", "a<C-R>=strftime('%Y-%m-%d %H:%M:%S')<CR><ESC>", {
    noremap = true,
    silent = true,
    desc = "追加插入本地化时间",
})
-- 普通模式下在上一行插入时间
vim.keymap.set("n", "<LocalLeader>tO", "O<C-R>=strftime('%Y-%m-%d %H:%M:%S')<CR><ESC>", {
    noremap = true,
    silent = true,
    desc = "在上一行插入本地化时间",
})
vim.keymap.set({ "n", "x" }, "<LocalLeader>tc", function()
    local mode = vim.api.nvim_get_mode().mode
    if mode == "v" or mode == "V" or mode == "\22" then
        custom_function.convert_visual_timestamp()
    else
        custom_function.convert_timestamp_at_cursor()
    end
end, {
    noremap = true,
    silent = true,
    desc = "转换时间戳",
})

-- NOTE: 函数注释
-- 在当前函数上方插入注释
vim.keymap.set(
    "n",
    "<LocalLeader>fO",
    "<cmd>NvimComment function<CR>",
    { noremap = true, silent = true, desc = "在当前函数上方插入注释" }
)
-- 在当前变量上方插入注释
vim.keymap.set(
    "n",
    "<LocalLeader>vO",
    "<cmd>NvimComment variable<CR>",
    { noremap = true, silent = true, desc = "在当前变量上方插入注释" }
)
-- 在当前宏上方插入注释
vim.keymap.set(
    "n",
    "<LocalLeader>mO",
    "<cmd>NvimComment macro<CR>",
    { noremap = true, silent = true, desc = "在当前宏上方插入注释" }
)

-- 原生lsp
vim.keymap.set("n", "<LocalLeader>lr", function()
    vim.lsp.buf.references()
end, {
    noremap = true,
    silent = true,
    desc = "LSP 引用",
})

-- 选择并插入 todo-comments 关键词
vim.keymap.set("n", "<LocalLeader>td", custom_function.insert_todo_keyword, {
    noremap = true,
    silent = true,
    desc = "插入 todo-comments 关键词",
})

-- NOTE:tab快捷键
-- Move to previous/next
vim.keymap.set("n", "<A-Up>", "<cmd>tabprevious<CR>", { noremap = true, silent = true, desc = "上一个标签页" })
vim.keymap.set("n", "<A-Down>", "<cmd>tabnext<CR>", { noremap = true, silent = true, desc = "下一个标签页" })
vim.keymap.set(
    "i",
    "<A-Up>",
    "<C-o><cmd>tabprevious<CR>",
    { noremap = true, silent = true, desc = "上一个标签页" }
)
vim.keymap.set("i", "<A-Down>", "<C-o><cmd>tabnext<CR>", { noremap = true, silent = true, desc = "下一个标签页" })

-- tab
-- 使用LocalLeader的原因防止误操作
vim.keymap.set(
    "n",
    "<LocalLeader>tn",
    "<cmd>$tabnew<CR>",
    { noremap = true, silent = true, desc = "在末尾新建标签页" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>to",
    "<cmd>tabonly<CR>",
    { noremap = true, silent = true, desc = "仅保留当前标签页" }
)

vim.keymap.set(
    { "n" },
    "<LocalLeader>tx",
    "<cmd>tabclose<CR>",
    { noremap = true, silent = true, desc = "关闭当前标签页" }
)

-- 当前终端中Alt-t和Esc-t映射的是相同的编码，导致Esc-t也会产生相同效果
vim.keymap.set("n", "<LocalLeader>t", function()
    local tabs = vim.api.nvim_list_tabpages()
    if #tabs < 3 then
        vim.notify(string.format("当前Tab数 < %d，无需跳转", #tabs), vim.log.levels.INFO)
        return
    end

    local input = vim.fn.input("请输入要跳转的 Tab Number: ")

    -- 空输入
    if input == nil or input == "" then
        vim.notify("未输入 Tab Number", vim.log.levels.INFO)
        return
    end

    -- 必须是正整数
    if not input:match("^%d+$") then
        vim.notify(string.format("'%s' 不是合法的 Tab Number", input), vim.log.levels.INFO)
        return
    end

    local tabnr = tonumber(input)

    if tabnr < 1 or tabnr > #tabs then
        vim.notify(string.format("Tab %d 不存在，当前共有 %d 个 Tab", tabnr, #tabs), vim.log.levels.INFO)
        return
    end

    vim.api.nvim_set_current_tabpage(tabs[tabnr])
end, {
    noremap = true,
    silent = true,
    desc = "交互式跳转到指定 Tab",
})

-- NOTE: Buffer
-- buffer 快捷键
vim.keymap.set(
    { "n" },
    "<A-.>",
    "<cmd>Tabby move_buf_next<CR>",
    { noremap = true, silent = true, desc = "向右移动当前缓冲区" }
)
vim.keymap.set(
    { "n" },
    "<A-,>",
    "<cmd>Tabby move_buf_prev<CR>",
    { noremap = true, silent = true, desc = "向左移动当前缓冲区" }
)
vim.keymap.set(
    { "n" },
    "<A-Right>",
    "<cmd>Tabby next_buf<CR>",
    { noremap = true, silent = true, desc = "下一个缓冲区" }
)
vim.keymap.set(
    { "n" },
    "<A-Left>",
    "<cmd>Tabby prev_buf<CR>",
    { noremap = true, silent = true, desc = "上一个缓冲区" }
)
-- 解决偶发一次删除多个buffer的现象
vim.keymap.set({ "n" }, "<A-d>", function()
    local current = vim.api.nvim_get_current_buf()
    local force = false

    if vim.bo[current].modified then
        local choice = vim.fn.confirm("Buffer has unsaved changes. Close anyway?", "&Yes\n&No", 2)
        if choice ~= 1 then
            return
        end
        force = true
    end

    local listed = vim.tbl_filter(function(buf)
        return vim.bo[buf].buflisted
    end, vim.api.nvim_list_bufs())

    if #listed == 1 then
        vim.cmd("enew")
    else
        vim.cmd("bnext")
    end

    vim.api.nvim_buf_delete(current, { force = force })
end, {
    desc = "删除当前缓冲区",
    silent = true,
})

-- NOTE: 窗口
-- 调整窗口小
vim.keymap.set(
    "n",
    "<C-Up>",
    "<cmd>resize -1<CR>",
    { noremap = true, silent = true, desc = "窗口高度减少大小 -1" }
)
vim.keymap.set(
    "n",
    "<C-Down>",
    "<cmd>resize +1<CR>",
    { noremap = true, silent = true, desc = "窗口高度增加大小 +1" }
)
vim.keymap.set(
    "n",
    "<C-Left>",
    "<cmd>vertical resize -3<CR>",
    { noremap = true, silent = true, desc = "窗口宽度调整 -3" }
)
vim.keymap.set(
    "n",
    "<C-Right>",
    "<cmd>vertical resize +3<CR>",
    { noremap = true, silent = true, desc = "窗口宽度调整 +3" }
)

-- NOTE: diagnostics
-- 2. 优化 float 窗口打开行为（通过自定义函数封装）
local function open_optimized_diagnostic_float()
    vim.diagnostic.open_float({
        -- 可选：限制窗口最大宽度/高度
        max_width = math.floor(vim.o.columns * 0.5), -- 最大宽度为屏幕50%
        max_height = math.floor(vim.o.lines * 0.4), -- 最大高度为屏幕40%
    })
end
vim.keymap.set(
    "n",
    "<space>e",
    open_optimized_diagnostic_float,
    { noremap = true, silent = true, desc = "打开诊断浮动窗口" }
)
vim.keymap.set(
    "n",
    "[d",
    custom_function.diagnostic_goto_prev,
    { noremap = true, silent = true, desc = "跳转到上一个诊断" }
)
vim.keymap.set(
    "n",
    "]d",
    custom_function.diagnostic_goto_next,
    { noremap = true, silent = true, desc = "跳转到下一个诊断" }
)
vim.keymap.set(
    "n",
    "<space>q",
    -- 不能直接传 vim.diagnostic.setloclist：keymap 回调会收到 { id, lhs, mode, ... }
    -- 这个表，它会被当成 opts 使用，污染 loclist 参数
    function()
        vim.diagnostic.setloclist()
    end,
    { noremap = true, silent = true, desc = "将诊断加入位置列表" }
)

vim.keymap.set(
    "n",
    "<LocalLeader>ac",
    custom_function.align_column,
    { noremap = true, silent = true, desc = "对齐列（末端对齐）" }
)

vim.keymap.set("n", "[[", "[[zt", {
    noremap = true,
    silent = true,
    desc = "跳转到上一个段落并居中",
})

----------------------------------------------------------Plugins-------------------------------------------------------------
-- nvim-ufo
-- Using ufo provider need remap `zR` and `zM`. If Neovim is 0.6.1, remap yourself
-- vim.keymap.set("n", "zR", require("ufo").openAllFolds, { noremap=true,silent = true, desc = "展开所有折叠" })
-- vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { noremap=true,silent = true, desc = "关闭所有折叠" })

-- NOTE: conform
-- vim.keymap.set({ "n", "v" }, "<space>f", require("conform").format, {noremap=true, silent=true, desc = "格式化当前缓冲区" })

-- 根据 Conform 的 filetype 配置，收集可供选区格式化菜单选择的“代码类型—格式化器”。
--
-- 参数:
--   conform: require("conform") 返回的模块，提供 filetype 配置和可用性查询。
--   bufnr:   当前缓冲区编号；动态格式化器配置和可用性检查都以此缓冲区为上下文。
--
-- 返回:
--   按显示名称排序的选项列表。每项包含 filetype、菜单显示名称 label 和格式化器名称 formatter。
--   如果没有已配置且可用的格式化器，则返回空列表。
--
-- 处理规则:
--   * 忽略 "_" 和 "*" 这类通用兜底配置，它们不代表具体代码类型。
--   * filetype 配置可以是表，也可以是接收 bufnr 并返回表的函数。
--   * 同一类型配置多个格式化器时，按配置顺序选择第一个可用项，作为缺省/备用链。
local function get_format_choices(conform, bufnr)
    local choices = {}

    for filetype, configured_formatters in pairs(conform.formatters_by_ft) do
        if filetype ~= "_" and filetype ~= "*" then
            local formatter_names = configured_formatters
            if type(formatter_names) == "function" then
                -- 例如根据当前缓冲区检测工具是否已安装，再决定返回哪些格式化器。
                formatter_names = formatter_names(bufnr)
            end

            if type(formatter_names) == "table" then
                for _, formatter in ipairs(formatter_names) do
                    if conform.get_formatter_info(formatter, bufnr).available then
                        -- 每种代码类型只添加一个可用格式化器，避免同一选区被多个工具重复处理。
                        table.insert(choices, {
                            filetype = filetype,
                            label = filetype,
                            formatter = formatter,
                        })
                        -- 配置顺序即优先级；找到首个可用项后无需继续检查。
                        break
                    end
                end
            end
        end
    end

    -- pairs() 的遍历顺序不固定，排序后菜单顺序保持稳定。
    table.sort(choices, function(a, b)
        return a.label < b.label
    end)
    return choices
end

vim.keymap.set({ "n", "v" }, "<space>f", function()
    local ok, conform = pcall(require, "conform")
    if not ok then
        vim.notify("conform not installed or enabled", vim.log.levels.WARN)
        return
    end
    local bufnr = vim.api.nvim_get_current_buf()
    local mode = vim.api.nvim_get_mode().mode

    if mode == "v" or mode == "V" then
        local range = custom_function.get_visual_selection_line_range("utf-16")
        if not range then
            vim.notify("无法获取当前可视选区范围", vim.log.levels.WARN)
            return
        end

        -- 这行是向 Neovim **立即发送一次未映射的 `<Esc>` 按键**：
        -- - `nvim_replace_termcodes(...)` 把字符串 `"<Esc>"` 转成 Neovim 可识别的按键码。
        -- - `nvim_feedkeys(..., "nx", false)` 将按键送入输入队列；`n` 表示不触发映射，`x` 表示立即执行。
        -- 用于退出Visual模式
        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)

        local choices = get_format_choices(conform, bufnr)
        if #choices == 0 then
            vim.notify("没有可用的格式化工具", vim.log.levels.WARN)
            return
        end

        vim.ui.select(choices, {
            prompt = "选择选区代码类型：",
            format_item = function(choice)
                return string.format("%s (%s)", choice.label, choice.formatter)
            end,
        }, function(choice)
            if not choice then
                return
            end

            conform.format({
                bufnr = bufnr,
                formatters = { choice.formatter },
                lsp_fallback = false,
                async = true,
                timeout_ms = 5000,
                range = range,
            })
        end)
    elseif mode == "\22" then
        vim.notify("暂不支持块选区格式化，请使用字符或行选区", vim.log.levels.WARN)
    else -- 普通模式（格式化整个文件）
        conform.format({
            bufnr = bufnr,
            lsp_fallback = false,
            -- async: 是否异步执行格式化。
            -- 作用: 控制 conform 是否以异步方式运行格式化程序以避免阻塞 UI。
            -- 取值范围: boolean (true/false)。
            -- 当前取值含义: true -> 异步执行，格式化在后台进行，不会阻塞编辑器交互。
            async = true,
            timeout_ms = 5000,
        })
    end
end, { noremap = true, silent = true, desc = "格式化文件或选中区域" })

-- NOTE: nvim-tree
vim.keymap.set(
    { "n", "v", "i" },
    "<F2>",
    "<cmd>NvimTreeToggle<CR>",
    { noremap = true, silent = true, desc = "打开文件树" }
)

-- NOTE: CodeCompanion
vim.keymap.set({ "n", "v" }, "<LocalLeader>cl", function()
    local ok, cc = pcall(require, "codecompanion")
    if not ok then
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
        return
    end
    cc.cli({ focus = true })
end, {
    desc = "打开 CodeCompanion CLI",
    -- 这里必须注释，因为在codecompanion cli界面需要将快捷键继续扩展
    -- noremap = true,
    silent = true,
})
-- 在当前 buffer 或选区中触发 CodeCompanion 的 CLI 提示，弹出输入框以手动输入自定义提示并与代理交互。
-- #{this} → 普通模式下是当前 buffer，视觉模式下是选区。
-- #{terminal} -> 终端输出
-- 可以用 #{buffer}、#{buffers}、#{diagnostics} 等引用
vim.keymap.set({ "n", "v" }, "<LocalLeader>cp", function()
    local ok, cc = pcall(require, "codecompanion")
    if not ok then
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
        return
    end
    cc.cli({
        -- 是否打开输入缓冲区, true表示打开
        -- 输入缓冲区 → 支持复杂提示和 slash 命令。
        prompt = true,
        -- 是否切入cli窗口，默认为true表示切入
        focus = false,
        -- 是否自动提交提示， 默认为false
        -- prompt为true时，submit会失效，只有直接传入字符串才会生效
        submit = true,
    })
end, { noremap = true, silent = true, desc = "向 CLI 代理发送提示" })
vim.keymap.set(
    { "n", "v" },
    "<LocalLeader>aa",
    "<cmd>CodeCompanionActions<CR>",
    { noremap = true, silent = true, desc = "打开 CodeCompanion Actions" }
)

vim.keymap.set({ "n" }, "<LocalLeader>ch", "<cmd>CodeCompanionHistory<CR>", {
    desc = "打开聊天历史列表",
    noremap = true,
    silent = true,
})

-- 如果你在 CLI 窗口里，调用 toggle() → 会隐藏 CLI，再次调用会重新显示。
-- 如果你在 chat 窗口里，调用 toggle() → 同样是隐藏/显示 chat。
-- 如果你同时有多个交互（chat + CLI），可以用 { 和 } 在它们之间循环切换，而 toggle() 是针对当前交互窗口的开关。
vim.keymap.set({ "n", "v" }, "<LocalLeader>ct", function()
    local ok, cc = pcall(require, "codecompanion")
    if not ok then
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
        return
    end
    cc.toggle()
end, {
    desc = "切换当前 CodeCompanion 窗口",
    noremap = true,
    silent = true,
})

-- 解释这段代码
-- 在chat解释代码
vim.keymap.set({ "v" }, "<LocalLeader>ae", function()
    local ok, cc = pcall(require, "codecompanion")
    if ok then
        if platform.is_office then
            cc.prompt("tplink_explain_code_view")
        else
            cc.prompt("explain_code_view")
        end
    else
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
    end
end, { noremap = true, silent = true, desc = "通过Chat Prompt解释当前代码" })

vim.keymap.set({ "n", "v" }, "<LocalLeader>ce", function()
    local ok, cc = pcall(require, "codecompanion")
    if not ok then
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
        return
    end
    cc.cli("#{this} 请解释这段代码", { focus = false, submit = true })
end, { noremap = true, silent = true, desc = "通过CLI解释当前代码" })

vim.keymap.set({ "v" }, "<LocalLeader>at", function()
    local ok, cc = pcall(require, "codecompanion")
    if ok then
        cc.prompt("tplink_translate")
    else
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
    end
end, { noremap = true, silent = true, desc = "通过Chat Prompt翻译当前内容" })

vim.keymap.set({ "n" }, "<LocalLeader>cr", function()
    local ok, cc = pcall(require, "codecompanion")
    if not ok then
        vim.notify("CodeCompanion not installed or enabled", vim.log.levels.WARN)
        return
    end
    cc.prompt("tplink_code_review_chat")
end, {
    desc = "使用CodeCompanion进行代码评审",
    noremap = true,
    silent = true,
})

-- NOTE: telescope
-- " Find files using Telescope command-line sugar.
-- live-grep 依赖于外部工具ripgrep， sudo apt install ripgrep
vim.keymap.set({ "i", "n" }, "<M-p>", function()
    if vim.bo.filetype ~= "TelescopePrompt" then
        vim.notify("当前不在 Telescope 窗口", vim.log.levels.INFO)
        return
    end
    local ok, telescope = pcall(require, "telescope.actions.layout")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end

    telescope.toggle_preview(vim.api.nvim_get_current_buf())
end, {
    noremap = true,
    silent = true,
    desc = "切换 Telescope 预览",
})

vim.keymap.set("n", "tfr", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.find_files()
end, { noremap = true, silent = true, desc = "搜索文件" })

vim.keymap.set("n", "tht", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.help_tags()
end, { noremap = true, silent = true, desc = "列出可用的帮助标签" })

-- 搜索光标下的字符串，可选限制为每个文件仅保留第一处匹配，供 tgs 和 tgr 共用。
local function grep_string_in_current_dir(first_match_per_file)
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    local search_cwd = vim.fn.expand("%:p:h")
    local opts = {
        cwd = search_cwd,
        attach_mappings = function(prompt_bufnr, map)
            local actions = require("telescope.actions")
            local action_state = require("telescope.actions.state")

            local function open_selected(prompt_bufnr)
                local picker = action_state.get_current_picker(prompt_bufnr)
                local selected = picker:get_multi_selection()

                if #selected == 0 then
                    actions.select_default(prompt_bufnr)
                    return
                end

                local files, seen = {}, {}
                for _, entry in ipairs(selected) do
                    local filename = entry.filename or entry.path
                    if filename then
                        if vim.fn.isabsolutepath(filename) == 0 then
                            filename = vim.fs.joinpath(search_cwd, filename)
                        end
                        filename = vim.fs.normalize(vim.fn.fnamemodify(filename, ":p"))

                        if not seen[filename] then
                            seen[filename] = true
                            table.insert(files, {
                                filename = filename,
                                lnum = entry.lnum,
                                col = entry.col,
                            })
                        end
                    end
                end

                if #files == 0 then
                    vim.notify("No selected files to open", vim.log.levels.WARN)
                    return
                end

                actions.close(prompt_bufnr)
                for _, entry in ipairs(files) do
                    vim.cmd("hide edit " .. vim.fn.fnameescape(entry.filename))
                    if entry.lnum then
                        vim.api.nvim_win_set_cursor(0, {
                            entry.lnum,
                            math.max((entry.col or 1) - 1, 0),
                        })
                    end
                end
            end

            map({ "i", "n" }, "<Tab>", function(bufnr)
                actions.toggle_selection(bufnr)
                actions.move_selection_next(bufnr)
            end)
            map({ "i", "n" }, "<S-Tab>", function(bufnr)
                actions.toggle_selection(bufnr)
                actions.move_selection_previous(bufnr)
            end)
            map({ "i", "n" }, "<CR>", open_selected)
            return true
        end,
    }

    if first_match_per_file then
        opts.additional_args = function()
            return { "--max-count=1" }
        end
    end

    telescope.grep_string(opts)
end

vim.keymap.set("n", "tgs", function()
    grep_string_in_current_dir(true)
end, {
    noremap = true,
    silent = true,
    desc = "按文件搜索光标下的字符串；每个文件仅显示首次匹配",
})

vim.keymap.set("n", "tgr", function()
    grep_string_in_current_dir()
end, {
    noremap = true,
    silent = true,
    desc = "搜索光标下的字符串；Tab 多选后回车在缓冲区中打开",
})

vim.keymap.set("n", "tlg", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.live_grep({ cwd = vim.fn.expand("%:p:h") })
end, { noremap = true, silent = true, desc = "实时搜索字符串并显示结果" })

vim.keymap.set("n", "tlb", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.buffers()
end, { noremap = true, silent = true, desc = "列出当前 Neovim 实例中的打开缓冲区" })

vim.keymap.set("n", "tts", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.treesitter()
end, {
    noremap = true,
    silent = true,
    desc = "列出来自 treesitter 查询的函数名、变量和其他符号",
})

vim.keymap.set("n", "tgd", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.lsp_definitions({ jump_type = "never" })
end, { noremap = true, silent = true, desc = "跳转到光标下单词的定义" })

vim.keymap.set("n", "tgb", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.git_branches({ jump_type = "never" })
end, {
    noremap = true,
    silent = true,
    desc = "列出当前目录的分支（在预览窗口显示）",
})

vim.keymap.set("n", "tgc", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.git_commits({ jump_type = "never" })
end, { noremap = true, silent = true, desc = "列出当前目录的提交（带差异预览）" })

vim.keymap.set("n", "tbc", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.git_bcommits({ jump_type = "never" })
end, { noremap = true, silent = true, desc = "列出当前缓冲区的提交（带差异预览）" })

vim.keymap.set("n", "tlr", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.lsp_references()
end, { noremap = true, silent = true, desc = "列出光标下单词的 LSP 引用" })

vim.keymap.set("n", "tcs", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.colorscheme({ enable_preview = true })
end, { noremap = true, silent = true, desc = "更改配色并预览" })

vim.keymap.set("n", "tic", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.lsp_incoming_calls()
end, {
    noremap = true,
    silent = true,
    desc = "列出光标下单词的 LSP 传入调用，跳转到引用处",
})
vim.keymap.set("n", "toc", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.lsp_outgoing_calls()
end, {
    noremap = true,
    silent = true,
    desc = "列出光标下单词的 LSP 传出调用，跳转到引用处",
})
vim.keymap.set("n", "tld", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.diagnostics({
        severity_limit = vim.diagnostic.severity.WARN,
        no_unlisted = true,
        sort_by = "severity",
    })
end, {
    noremap = true,
    silent = true,
    desc = "列出所有 buffer 的诊断（警告及以上，按严重级别排序）",
})

vim.keymap.set("n", "tff", function()
    local ok, _ = pcall(require, "telescope._extensions.frecency")
    if not ok then
        vim.notify("telescope-frecency not installed or enabled", vim.log.levels.WARN)
        return
    end

    local ok, telescope = pcall(require, "telescope")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.extensions.frecency.frecency({
        workspace = "CWD",
        path_display = { "shorten" },
        theme = "ivy",
    })
end, { noremap = true, silent = true, desc = "frecency 搜索（短路径，ivy 主题）" })
vim.keymap.set("n", "tfw", function()
    local ok, _ = pcall(require, "telescope._extensions.frecency")
    if not ok then
        vim.notify("telescope-frecency not installed or enabled", vim.log.levels.WARN)
        return
    end

    local ok, telescope = pcall(require, "telescope")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end

    telescope.extensions.frecency.frecency({
        workspace = "CWD",
    })
end, { noremap = true, silent = true, desc = "frecency 搜索（工作区）" })

-- NOTE: FzfLua
vim.keymap.set("n", "fgd", "<cmd>FzfLua lsp_definitions<CR>", { noremap = true, silent = true, desc = "定义" })
vim.keymap.set("n", "fgD", "<cmd>FzfLua lsp_declarations<CR>", { noremap = true, silent = true, desc = "声明" })
vim.keymap.set("n", "flr", "<cmd>FzfLua lsp_references<CR>", { noremap = true, silent = true, desc = "引用" })
vim.keymap.set("n", "flf", "<cmd>FzfLua lsp_finder<CR>", { noremap = true, silent = true, desc = "所有 LSP 位置" })
vim.keymap.set("n", "fli", "<cmd>FzfLua lsp_implementations<CR>", { noremap = true, silent = true, desc = "实现" })
vim.keymap.set("n", "flt", "<cmd>FzfLua lsp_typedefs<CR>", { noremap = true, silent = true, desc = "类型定义" })
vim.keymap.set("n", "fca", "<cmd>FzfLua code_action<CR>", { noremap = true, silent = true, desc = "代码操作" })
vim.keymap.set("n", "fic", function()
    custom_function.incoming_call_chain()
end, { noremap = true, silent = true, desc = "显示传入调用" })
vim.keymap.set(
    "n",
    "foc",
    "<cmd>FzfLua lsp_outgoing_calls<CR>",
    { noremap = true, silent = true, desc = "显示传出调用" }
)

vim.keymap.set(
    "n",
    "fgc",
    "<cmd>FzfLua git_commits<CR>",
    { noremap = true, silent = true, desc = "Git 提交日志（项目）" }
)
vim.keymap.set(
    "n",
    "fgb",
    "<cmd>FzfLua git_bcommits<CR>",
    { noremap = true, silent = true, desc = "Git 提交日志（缓冲区）" }
)
vim.keymap.set(
    "n",
    "fgr",
    "<cmd>FzfLua grep_cword<CR>",
    { noremap = true, silent = true, desc = "搜索光标下的单词" }
)

-- NOTE: Toggleterm
-- 设置toggleterm的快捷键，使其能够在打开终端的情况下切换到其他窗口
-- 定义在本文件（快捷键集中管理的项目约定），由 toggleterm 的 on_open 显式 require 调用；
-- 参数化 bufnr 是因为浮动终端的 on_open 触发点不保证当前 buffer 就是终端本体，
-- 原先的 buffer = 0 会在调用时刻解析到错误的 buffer
function _G.set_terminal_keymaps(bufnr)
    bufnr = bufnr or 0
    local opts = { noremap = true, silent = true, buffer = bufnr }

    vim.keymap.set("t", "<esc>", [[<C-\><C-n>]], opts)
    vim.keymap.set("t", "jk", [[<C-\><C-n>]], opts)
    -- 有些终端模拟器上，<Backspace>按键会发送0x08，与<C-h>一致，下面的映射就可能导致<BS>失效，需要修改终端模拟对<BS>的配置
    vim.keymap.set("t", "<C-h>", [[<cmd>wincmd h<CR>]], opts)
    vim.keymap.set("t", "<C-j>", [[<cmd>wincmd j<CR>]], opts)
    vim.keymap.set("t", "<C-k>", [[<cmd>wincmd k<CR>]], opts)
    vim.keymap.set("t", "<C-l>", [[<cmd>wincmd l<CR>]], opts)
    vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
    vim.keymap.set("t", "<C-q>", function()
        local job_id = vim.b[bufnr].terminal_job_id
        if job_id then
            vim.fn.jobstop(job_id)
        end
        vim.api.nvim_buf_delete(bufnr, { force = true })
    end, opts)
end

-- NOTE: lspsaga
vim.keymap.set("n", "K", "<cmd>Lspsaga hover_doc<CR>", { noremap = true, silent = true, desc = "Lspsaga 查看文档" })
vim.keymap.set(
    "n",
    "pd",
    "<cmd>Lspsaga peek_definition<CR>",
    { noremap = true, silent = true, desc = "Lspsaga 查看定义" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>ca",
    "<cmd>Lspsaga code_action<CR>",
    { noremap = true, silent = true, desc = "Lspsaga 代码扩展" }
)

if platform.is_linux or platform.is_mac then
    -- nvim-dap
    vim.keymap.set("n", "<F5>", "<cmd>DapContinue<CR>", { noremap = true, silent = true, desc = "启动/继续调试" })
    vim.keymap.set("n", "<C-F5>", "<cmd>DapTerminate<CR>", { noremap = true, silent = true, desc = "终止调试" })
    vim.keymap.set(
        "n",
        "<F6>",
        "<cmd>DapToggleBreakpoint<CR>",
        { noremap = true, silent = true, desc = "切换断点" }
    )
    vim.keymap.set(
        "n",
        "<C-F6>",
        "<cmd>DapClearBreakpoints<CR>",
        { noremap = true, silent = true, desc = "清除断点" }
    )
    vim.keymap.set("n", "<F10>", "<cmd>DapStepOver<CR>", { noremap = true, silent = true, desc = "单步跳过" })
    vim.keymap.set("n", "<F11>", "<cmd>DapStepInto<CR>", { noremap = true, silent = true, desc = "单步进入" })
    vim.keymap.set("n", "<S-F11>", "<cmd>DapStepOut<CR>", { noremap = true, silent = true, desc = "单步跳出" })
    -- nvim-view-dap
    vim.keymap.set(
        "n",
        "<LocalLeader>dw",
        "<cmd>DapViewWatch<CR>",
        { noremap = true, silent = true, desc = "单步跳出" }
    )
end
-- NOTE: Outline
vim.keymap.set("n", "<F12>", function()
    local ok, outline = pcall(require, "outline")
    if not ok then
        vim.notify("outline not installed or enabled", vim.log.levels.WARN)
        return
    end
    if vim.bo.filetype == "NvimTree" then
        vim.notify("当前 buffer 不支持 Outline", vim.log.levels.WARN)
        return
    end
    vim.cmd.Outline()
end, { noremap = true, silent = true, desc = "切换大纲" })

-- NOTE: gitsigns
-- 定义在本文件（快捷键集中管理的项目约定），由 gitsigns 的 on_attach 显式 require 调用。
-- 相对原实现的两处修正：
--   1) expr 映射的求值窗口内用 defer_fn 执行 vim.cmd("normal! zz") 有触发 E5108/E1235 的风险，
--      居中改由 nav_hunk 的 center 参数完成
--   2) 每次按键都 require("gitsigns")，改为闭包内持有一次引用
-- 注意 [c 与 ]c 的 target 是刻意不对称的（见下方 nav_hunk 调用）：
--   ]c 向下遍历 "all"  — 包含已 staged 的 hunk，便于逐个检视变更
--   [c 向上遍历 "unstaged" — 只在未暂存的改动间往复，便于修改时定位
function _G.set_gitsign_keymap(bufnr)
    local gs = package.loaded.gitsigns or require("gitsigns")

    -- diff 模式下直接返回方向键触发原生动作，否则调度 nav_hunk 并吞掉本次按键
    local function nav_hunk(direction, lhs, target)
        if vim.wo.diff then
            return lhs
        end
        vim.schedule(function()
            gs.nav_hunk(direction, { preview = true, target = target, center = true })
        end)
        return "<Ignore>"
    end

    vim.keymap.set("n", "]c", function()
        return nav_hunk("next", "]c", "all")
    end, { noremap = true, silent = true, expr = true, buffer = bufnr, desc = "跳到下一个差异" })
    vim.keymap.set("n", "[c", function()
        return nav_hunk("prev", "[c", "unstaged")
    end, { noremap = true, silent = true, expr = true, buffer = bufnr, desc = "跳到上一个差异" })

    -- hunk stage
    vim.keymap.set("n", "ghs", function()
        gs.stage_hunk()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "暂存补丁块" })
    -- hunk unstage
    -- 注意：undo_stage_hunk() 已废弃，且仅能撤销"当前会话内"通过 stage_hunk()
    -- 暂存的最后一个 hunk（基于内部栈，与光标位置无关），一旦 hunk 是之前
    -- 会话/外部 git add 暂存的，或使用了 stage_buffer()，该函数会静默失败。
    -- 新版 gitsigns 中 stage_hunk() 对已暂存的 hunk 会自动切换为取消暂存，
    -- 且按光标位置定位，因此改用 stage_hunk() 实现取消暂存。
    vim.keymap.set("n", "ghu", function()
        gs.stage_hunk()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "取消暂存补丁块" })
    -- hunk reset
    vim.keymap.set("n", "ghr", function()
        gs.reset_hunk()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "重置补丁块" })
    -- buffer stage
    vim.keymap.set("n", "gbs", function()
        gs.stage_buffer()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "暂存缓冲区" })
    -- buffer reset
    vim.keymap.set("n", "gbr", function()
        gs.reset_buffer()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "重置缓冲区" })
    -- buffer blame
    vim.keymap.set("n", "ggb", function()
        gs.blame()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "查看缓冲区 Blame" })
    -- buffer line blame
    vim.keymap.set("n", "gbl", function()
        gs.blame_line()
    end, { noremap = true, silent = true, buffer = bufnr, desc = "查看当前行的 Blame" })
end

-- NOTE: neogit
vim.keymap.set("n", "<LocalLeader>ng", "<cmd>Neogit<CR>", { noremap = true, silent = true, desc = "Neogit" })

-- NOTE: lspconfig
vim.keymap.set(
    "n",
    "<LocalLeader>abc",
    "<cmd>LspAttachBuffer<CR>",
    { noremap = true, silent = true, desc = "附加当前缓冲区" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>aba",
    "<cmd>LspAttachAll<CR>",
    { noremap = true, silent = true, desc = "附加所有缓冲区" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>dbc",
    "<cmd>LspDetachBuffer<CR>",
    { noremap = true, silent = true, desc = "分离当前缓冲区" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>dba",
    "<cmd>LspDetachAll<CR>",
    { noremap = true, silent = true, desc = "分离所有缓冲区" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>dbo",
    "<cmd>LspDetachOthers<CR>",
    { noremap = true, silent = true, desc = "分离其他缓冲区" }
)

vim.keymap.set(
    "n",
    "<LocalLeader>cea",
    "<cmd>LspCopilotEnable<CR>",
    { noremap = true, silent = true, desc = "附加所有缓冲区到copilot" }
)
vim.keymap.set(
    "n",
    "<LocalLeader>cda",
    "<cmd>LspCopilotDisable<CR>",
    { noremap = true, silent = true, desc = "分离所有缓冲区到copilot" }
)

-- NOTE: TreeSitter
-- nvim-treesitter-textobject
-- -- 快捷键映射
vim.keymap.set("n", "]f", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.move")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.goto_next_start("@function.outer")
end, { noremap = true, silent = true, desc = "下一个 function" })

vim.keymap.set("n", "[f", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.move")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.goto_previous_start("@function.outer")
end, { noremap = true, silent = true, desc = "上一个 function" })

vim.keymap.set("n", "]i", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.move")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.goto_next_start("@conditional.outer")
end, { noremap = true, silent = true, desc = "下一个 if 语句" })

vim.keymap.set("n", "[i", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.move")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.goto_previous_start("@conditional.outer")
end, { noremap = true, silent = true, desc = "上一个 if 语句" })

-- You can use the capture groups defined in `textobjects.scm`
vim.keymap.set({ "x", "o" }, "af", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.select")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.select_textobject("@function.outer", "textobjects")
end, { noremap = true, silent = true, desc = "选择整个函数" })
vim.keymap.set({ "x", "o" }, "if", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.select")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.select_textobject("@function.inner", "textobjects")
end, { noremap = true, silent = true, desc = "选择函数内部" })
vim.keymap.set({ "x", "o" }, "ai", function()
    local ok, treesitter = pcall(require, "nvim-treesitter-textobjects.select")
    if not ok then
        vim.notify("nvim-treesitter-textobjects not installed or enabled", vim.log.levels.WARN)
        return
    end
    treesitter.select_textobject("@conditional.outer", "textobjects")
end, { noremap = true, silent = true, desc = "选择整个条件语句" })

-- NOTE: zen-mode
vim.keymap.set("n", "<LocalLeader>z", function()
    if vim.bo.filetype == "NvimTree" or vim.bo.filetype == "Outline" then
        vim.notify("当前 buffer 不支持 ZenMode", vim.log.levels.WARN)
        return
    end
    vim.cmd.ZenMode()
end, { noremap = true, silent = true, desc = "专注模式" })

-- NOTE: todo-comments
vim.keymap.set("n", "]t", function()
    local ok, todo = pcall(require, "todo-comments")
    if not ok then
        vim.notify("todo-comments not installed or enabled", vim.log.levels.WARN)
        return
    end
    todo.jump_next()
end, { noremap = true, silent = true, desc = "跳转到下一个 TODO 注释" })

vim.keymap.set("n", "[t", function()
    local ok, todo = pcall(require, "todo-comments")
    if not ok then
        vim.notify("todo-comments not installed or enabled", vim.log.levels.WARN)
        return
    end
    todo.jump_prev()
end, { noremap = true, silent = true, desc = "跳转到上一个 TODO 注释" })

-- NOTE: gerrit
vim.keymap.set("n", "<LocalLeader>gr", function()
    local change = vim.fn.input("Change: ")
    if change ~= "" then
        vim.cmd("Gerrit " .. change)
    end
end, { noremap = true, silent = true, desc = "Gerrit" })
vim.keymap.set(
    "n",
    "<LocalLeader>grd",
    "<cmd>Gerrit dashboard<CR>",
    { noremap = true, silent = true, desc = "Gerrit 仪表板" }
)
vim.keymap.set("n", "<LocalLeader>grf", function()
    local change = vim.fn.input("GerritDiff Change: ")
    if change ~= "" then
        vim.cmd("Gerrit diff " .. change)
    end
end, { noremap = true, silent = true, desc = "查看 Gerrit 差异" })
vim.keymap.set("n", "<LocalLeader>gra", function()
    vim.cmd("GerritAIReview")
end, { noremap = true, silent = true, desc = "使用AI Review Gerrit差异" })

-- NOTE: which-key
vim.keymap.set("n", "<LocalLeader>?", "<cmd>WhichKey<CR>", { noremap = true, silent = true, desc = "查看快捷键" })

-- NOTE: persisted
-- 会话保存与恢复
vim.keymap.set("n", "<LocalLeader>ss", function()
    vim.cmd("Persisted save")
    vim.notify("Saved session")
end, { noremap = true, silent = true, desc = "保存会话" })
vim.keymap.set(
    "n",
    "<LocalLeader>sl",
    "<cmd>Persisted load<CR>",
    { noremap = true, silent = true, desc = "加载会话" }
)
vim.keymap.set(
    "n",
    "tls",
    "<cmd>Telescope persisted<CR>",
    { noremap = true, silent = true, desc = "使用Telescope预览会话" }
)

-- NOTE: nvim-lint
-- 诊断功能
vim.keymap.set("n", "<LocalLeader>lt", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local enabled = vim.diagnostic.is_enabled({ bufnr = bufnr })
    vim.diagnostic.enable(not enabled, { bufnr = bufnr })
    vim.notify("当前诊断的启用状态是 " .. tostring(not enabled))
end, { noremap = true, silent = true, desc = "切换当前缓冲区诊断" })

-- NOTE: render-markdown
vim.keymap.set("n", "<LocalLeader>mr", "<cmd>RenderMarkdown buf_toggle<CR>", {
    noremap = true,
    silent = true,
    desc = "切换当前 Markdown 缓冲区渲染",
})

-- NOTE: nvim-tmux-navigation
local ok, nvim_tmux_nav = pcall(require, "nvim-tmux-navigation")
if not ok then
    vim.notify(
        "nvim-tmux-navigation 未安装或加载失败，相关快捷键未注册: " .. tostring(nvim_tmux_nav),
        vim.log.levels.WARN
    )
else
    -- Neovim 窗口与 tmux pane 间导航
    vim.keymap.set(
        "n",
        "<C-h>",
        nvim_tmux_nav.NvimTmuxNavigateLeft,
        { noremap = true, silent = true, desc = "切换到左侧窗口（Neovim/Tmux）" }
    )
    vim.keymap.set(
        "n",
        "<C-j>",
        nvim_tmux_nav.NvimTmuxNavigateDown,
        { noremap = true, silent = true, desc = "切换到下方窗口（Neovim/Tmux）" }
    )
    vim.keymap.set(
        "n",
        "<C-k>",
        nvim_tmux_nav.NvimTmuxNavigateUp,
        { noremap = true, silent = true, desc = "切换到上方窗口（Neovim/Tmux）" }
    )
    vim.keymap.set(
        "n",
        "<C-l>",
        nvim_tmux_nav.NvimTmuxNavigateRight,
        { noremap = true, silent = true, desc = "切换到右侧窗口（Neovim/Tmux）" }
    )
    vim.keymap.set(
        "n",
        "<C-\\>",
        nvim_tmux_nav.NvimTmuxNavigateLastActive,
        { noremap = true, silent = true, desc = "切换到上一个活动窗口（Neovim/Tmux）" }
    )
    vim.keymap.set(
        "n",
        "<C-Space>",
        nvim_tmux_nav.NvimTmuxNavigateNext,
        { noremap = true, silent = true, desc = "切换到下一个窗口（Neovim/Tmux）" }
    )
end

-- NOTE: diffview
local ok, diffview = pcall(require, "diffview")
if not ok then
    vim.notify(
        "diffview 未安装或加载失败，相关快捷键未注册: " .. tostring(diffview),
        vim.log.levels.WARN
    )
else
    vim.keymap.set("n", "<LocalLeader>dfh", function()
        vim.ui.input({ prompt = "DiffviewFileHistory 参数（%表示当前文件）: " }, function(args)
            if args == nil then
                return -- Esc 取消
            end

            local command = "DiffviewFileHistory"
            if args:match("%S") then
                command = command .. " " .. args
            end
            vim.cmd(command)
        end)
    end, {
        noremap = true,
        silent = true,
        desc = "查看 Diffview 文件历史",
    })

    vim.keymap.set("n", "<LocalLeader>dfo", function()
        vim.ui.input({ prompt = "DiffviewOpen 参数（HEAD/<commit-sha>等）: " }, function(args)
            if args == nil then
                return -- Esc 取消
            end

            local command = "DiffviewOpen"
            if args:match("%S") then
                command = command .. " " .. args
            end
            vim.cmd(command)
        end)
    end, {
        noremap = true,
        silent = true,
        desc = "打开 Diffview 比较视图",
    })
    vim.keymap.set("n", "<LocalLeader>dfc", function()
        vim.cmd("DiffviewClose")
    end, {
        noremap = true,
        silent = true,
        desc = "关闭 Diffview 比较视图",
    })
end
