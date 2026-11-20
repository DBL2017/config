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
    "<LocalLeader>tc",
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
    vim.diagnostic.config({
        virtual_lines = false,
    })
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

-- 格式化
-- vim.keymap.set({ "n", "v" }, "<space>f", require("conform").format, {noremap=true, silent=true, desc = "格式化当前缓冲区" })
-- 快捷键配置
vim.keymap.set({ "n", "v" }, "<space>f", function(args)
    local ok, conform = pcall(require, "conform")
    if not ok then
        vim.notify("conform not installed or enabled", vim.log.levels.WARN)
        return
    end
    local mode = vim.api.nvim_get_mode().mode

    if mode == "v" or mode == "V" then
        -- 用 getpos 获取可视选区起止：{bufnum, lnum, col, off}
        local vpos = vim.fn.getpos("v") -- {buf, lnum, col, off}
        local cpos = vim.fn.getpos(".") -- {buf, lnum, col, off}

        local srow, erow = vpos[2], cpos[2]

        if srow > erow then
            srow, erow = erow, srow
        end

        -- 取结束行长度作为“行末列”
        -- #end_line 是字节偏移，而 conform.format 的 range 列最终会被
        -- vim.lsp.util.make_given_range_params(..., client.offset_encoding) 按
        -- “编码索引”解释，直接塞字节数在中文注释行尾必然列偏移。
        -- vim.str_utfindex/str_byteindex 负责换算。注意 0.12 的真实签名是
        -- (s, encoding, index)，编码串在第二参；写成 ("utf-16", s) 会把行内容
        -- 当 encoding 校验，直接 E5108: encoding: expected ?。
        -- 编码取扩展点的“最大公约数”utf-16，理由见下方 notes。
        local end_line = vim.api.nvim_buf_get_lines(0, erow - 1, erow, true)[1] or ""
        local end_col = vim.str_byteindex(end_line, "utf-16", vim.str_utfindex(end_line, "utf-16"))

        local range = {
            start = { srow - 1, 0 },
            ["end"] = { erow - 1, end_col },
        }

        -- print("格式化范围:", vim.inspect(range))

        -- notes（刻意保留的技术债，改动 range 计算前先读）：
        -- 1) 编码耦合：客户端 range 的列会被 conform 传给
        --    vim.lsp.util.make_given_range_params(..., client.offset_encoding)，
        --    即“按每个 LSP 声明的编码解释同一批列号”。这里固定按 utf-16 编码，
        --    只有当 LSP 用 utf-16 上报/消费字符偏移时才严格正确（clangd 是 utf-16，
        --    本项目 C/C++ 主路径，BOM 行偏移能对齐正是这个原因）。
        --    若某 LSP 用 utf-8（rust-analyzer）且选区含非 ASCII，仍有偏移。
        --    扩展点：{ "textDocument/rangeFormatting", { bufnr = 0 } }，在
        --    LspRequest/LspServerSupportRequest 里取 offset_encoding。
        -- 2) 未修复：块可视(Ctrl-V，mode 为 "\6")落进 else 分支，格式化整个文件；
        --    且 v/V 分支的 end_col 取整行行末而非可视列（start 是行首 0 列，不受编码影响）。
        -- 3) 未修复：async = true 时未在回调改 buffer 前退出可视；vim.lsp.util.apply_text_edits
        --    只把光标 clamp 到合法范围、不跟随编辑平移，插入点会停在选区末。
        -- 4) 自定义格式化器的 offset_encoding 恒为 utf-8（nvim 官方 formatter 是 utf-16，
        --    由自身负责编码），格式化含非 ASCII 文本的行时列偏移基本不可避免：
        --    range_args 与 range offset_encoding 在 conform 里没有联动钩子。

        conform.format({
            lsp_fallback = false,
            -- async: 是否异步执行格式化。
            -- 作用: 控制 conform 是否以异步方式运行格式化程序以避免阻塞 UI。
            -- 取值范围: boolean (true/false)。
            -- 当前取值含义: true -> 异步执行，格式化在后台进行，不会阻塞编辑器交互。
            async = true,
            timeout_ms = 5000,
            range = range,
        })
    else -- 普通模式（格式化整个文件）
        conform.format({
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

-- 文件树
vim.keymap.set(
    { "n", "v", "i" },
    "<F2>",
    "<cmd>NvimTreeToggle<CR>",
    { noremap = true, silent = true, desc = "打开文件树" }
)

-- CodeCompanion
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

-- telescope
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

vim.keymap.set("n", "tgs", function()
    local ok, telescope = pcall(require, "telescope.builtin")
    if not ok then
        vim.notify("telescope not installed or enabled", vim.log.levels.WARN)
        return
    end
    telescope.grep_string({ cwd = vim.fn.expand("%:p:h") })
end, {
    noremap = true,
    silent = true,
    desc = "在当前工作目录中搜索光标下的字符串",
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

-- FzfLua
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

-- Toggleterm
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

-- lspsaga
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
-- Outline
vim.keymap.set("n", "<F12>", function()
    if vim.bo.filetype == "NvimTree" then
        vim.notify("当前 buffer 不支持 Outline", vim.log.levels.WARN)
        return
    end
    vim.cmd.Outline()
end, { noremap = true, silent = true, desc = "切换大纲" })

-- gitsigns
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

-- neogit
vim.keymap.set("n", "<LocalLeader>ng", "<cmd>Neogit<CR>", { noremap = true, silent = true, desc = "Neogit" })

--lspconfig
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

-- 判断 bullets 是否可用
local function has_bullets()
    -- bullets.vim 暴露的是命令，不是 bullets#init 函数。
    return vim.fn.exists(":BulletDemote") == 2
end

-- <Plug> 映射必须允许递归展开。
-- insert 模式 Tab → bullets 缩进
vim.keymap.set("i", "<Tab>", function()
    if has_bullets() and (vim.bo.filetype == "markdown" or vim.bo.filetype == "text") then
        return "<Plug>(bullets-demote)"
    end
    return "\t"
end, { remap = true, silent = true, expr = true })

-- insert 模式 Shift-Tab → 反缩进
vim.keymap.set("i", "<S-Tab>", function()
    if has_bullets() and (vim.bo.filetype == "markdown" or vim.bo.filetype == "text") then
        return "<Plug>(bullets-promote)"
    end
    -- 不返回 <S-Tab>，否则 remap=true 会再次触发当前映射。
    return ""
end, { remap = true, silent = true, expr = true })

-- zen-mode
vim.keymap.set("n", "<LocalLeader>z", function()
    if vim.bo.filetype == "NvimTree" or vim.bo.filetype == "Outline" then
        vim.notify("当前 buffer 不支持 ZenMode", vim.log.levels.WARN)
        return
    end
    vim.cmd.ZenMode()
end, { noremap = true, silent = true, desc = "专注模式" })

-- todo-comments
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

-- gerrit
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

-- which-key
vim.keymap.set("n", "<LocalLeader>?", "<cmd>WhichKey<CR>", { noremap = true, silent = true, desc = "查看快捷键" })

-- persisted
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

-- nvim-lint
-- 诊断功能
vim.keymap.set("n", "nlt", function()
    local bufnr = vim.api.nvim_get_current_buf()
    local enabled = vim.diagnostic.is_enabled({ bufnr = bufnr })

    vim.diagnostic.enable(not enabled, { bufnr = bufnr })

    if not enabled then
        local ft = vim.bo[bufnr].filetype
        local lint = require("lint")
        -- 只有配置了 linter 的文件类型才执行
        if lint.linters_by_ft[ft] then
            lint.try_lint()
        end
    end
end, { noremap = true, silent = true, desc = "切换当前缓冲区诊断" })
