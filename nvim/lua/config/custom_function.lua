local usage_frequency = require("config.usage_frequency")

-- 统一剪贴板写入
-- basic.lua 已配置 vim.o.clipboard = "unnamedplus"，setreg("+") 即写系统剪贴板。
-- 旧实现额外调用 system("xclip"/"pbcopy") 属冗余且有害：
--   * Linux: xclip 子进程重复写一次，无 X11 的 tmux/SSH 会话下静默失败
--   * macOS: system("pbcopy", str) 把字符串当作文件名参数传给 pbcopy，
--            pbcopy 从空 stdin 读取，等价于清空系统剪贴板
local function copy_to_clipboard(text)
    vim.fn.setreg("+", text)
end

-- 解析当前 buffer 文件的路径表示
-- path_type:
-- 0 仅文件名
-- 1 绝对路径
-- 2 相对项目根目录
-- 3 所在目录
local function resolve_path(path_type)
    local file_full_name = vim.fn.expand("%:p")

    if path_type == 0 then
        return vim.fn.fnamemodify(file_full_name, ":t")
    end

    if path_type == 1 then
        return file_full_name
    end

    if path_type == 3 then
        return vim.fn.fnamemodify(file_full_name, ":h")
    end

    -- 获取当前文件的合理根目录，据此得到相对路径
    local root_markers = { ".git" }
    local root = vim.fs.find(root_markers, { upward = true, path = vim.fn.expand("%:p:h") })[1]
    local root_dir = root and vim.fs.dirname(root)
    if root_dir and string.sub(file_full_name, 0, #root_dir) == root_dir then
        return string.sub(file_full_name, #root_dir + 2)
    end

    return file_full_name
end

local function copy_current_filepath()
    local dir_path = resolve_path(3)
    vim.notify("Copied " .. dir_path)

    copy_to_clipboard(dir_path)
end

-- 获取当前行的commit
local function get_line_commit(opts)
    opts = opts or {}

    -- 检查是否在Git仓库
    local inside_work_tree = vim.fn.systemlist({ "git", "rev-parse", "--is-inside-work-tree" })
    if vim.v.shell_error ~= 0 or inside_work_tree[1] ~= "true" then
        vim.notify("Not in Git repository", vim.log.levels.ERROR)
        return
    end

    local filename = vim.fn.expand("%:p")
    if filename == "" then
        vim.notify("No file name for current buffer", vim.log.levels.WARN)
        return
    end

    local line_num = vim.fn.line(".")

    -- 使用更可靠的porcelain格式
    local blame_output = vim.fn.systemlist({
        "git",
        "blame",
        "-L",
        string.format("%d,%d", line_num, line_num),
        "--porcelain",
        "--",
        filename,
    })

    if vim.v.shell_error ~= 0 or #blame_output == 0 then
        vim.notify("Failed to get commit info", vim.log.levels.WARN)
        return
    end

    -- 修复1：获取列表第一项
    local blame_line = blame_output[1]
    if not blame_line then
        vim.notify("Empty blame output", vim.log.levels.WARN)
        return
    end

    -- 修复2：增加SHA格式校验
    local sha = blame_line:match("^%x+")
    if not sha or #sha ~= 40 or sha:match("^0+$") then
        vim.notify("Invalid commit SHA", vim.log.levels.WARN)
        return
    end

    if opts.short ~= false then
        sha = sha:sub(1, 7)
    end

    if opts.copy ~= false then
        vim.notify("Copied " .. sha)
        copy_to_clipboard(sha)
    end
    -- vim.notify("Copied SHA: " .. sha, vim.log.levels.INFO)
    return sha
end

-- 查看当前行所在的commit信息
local function show_line_commit()
    local sha = get_line_commit({ copy = false, short = false })
    if not sha then
        vim.notify("No Git commit found for this line.", vim.log.levels.WARN)
        return
    end

    local ok, fzf_lua = pcall(require, "fzf-lua")
    if not ok then
        vim.notify("fzf-lua not installed or enabled", vim.log.levels.WARN)
        return
    end

    fzf_lua.git_commits({
        -- %C(yellow)%h%Creset，%h指的是短commit sha
        cmd = string.format(
            [[git log --color --pretty=format:"%%C(yellow)%%h%%Creset %%Cgreen(%%><(12)%%cr%%><|(12))%%Creset %%s %%C(blue)<%%an>%%Creset" -n 1 %s]],
            vim.fn.shellescape(sha)
        ),
        preview = "git show --color {1}",
        fzf_opts = { ["--no-multi"] = true },
    })
end

-- 对比当前行所在的commit与当前文件的差异
local function git_diff_with_commit_sha()
    -- 获取当前文件 Git Blame 信息
    local gitsigns = require("gitsigns")
    local sha = get_line_commit()
    if sha then
        -- 调用 Gitsigns 对比当前文件与该 Commit 的差异
        gitsigns.diffthis(sha)
        vim.notify("Diff with commit: " .. sha, vim.log.levels.INFO)
        return
    end
    vim.notify("No Git commit found for this line.", vim.log.levels.WARN)
end

-- 可视选区可能带有首尾空白，去除后再校验完整时间戳。
local function trim_timestamp_text(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- 只接受秒级或毫秒级 Unix 时间戳，并按本地时区显示。
local function show_timestamp_conversion(timestamp)
    if type(timestamp) ~= "string" or not timestamp:match("^%d+$") or (#timestamp ~= 10 and #timestamp ~= 13) then
        vim.notify("仅支持 10 位秒级或 13 位毫秒级 Unix 时间戳", vim.log.levels.WARN)
        return
    end

    local value = tonumber(timestamp)
    if not value then
        vim.notify("无法解析时间戳", vim.log.levels.WARN)
        return
    end

    local milliseconds
    if #timestamp == 13 then
        -- os.date 接收秒数；拆分并保留毫秒余数。
        milliseconds = value % 1000
        value = math.floor(value / 1000)
    end

    -- 不同平台支持的时间范围可能不同，避免 os.date 超范围时中断。
    local ok, local_time = pcall(os.date, "%Y-%m-%d %H:%M:%S", value)
    if not ok or type(local_time) ~= "string" then
        vim.notify("时间戳超出本地时间可转换范围", vim.log.levels.WARN)
        return
    end

    if milliseconds then
        local_time = string.format("%s.%03d", local_time, milliseconds)
    end

    vim.notify(string.format("时间戳转换: %s -> %s", timestamp, local_time), vim.log.levels.INFO)
end

-- 避免把标识符、小数或带符号数值中的数字片段误判为时间戳。
local function is_timestamp_adjacent_character(char)
    return char ~= "" and (char:match("[%w_.]") ~= nil or char == "+" or char == "-")
end

-- 普通模式只提取光标所在的连续数字串，位数由转换函数统一校验。
local function get_timestamp_under_cursor()
    local cursor = vim.api.nvim_win_get_cursor(0)
    local line = vim.api.nvim_buf_get_lines(0, cursor[1] - 1, cursor[1], true)[1]
    if not line then
        return nil, "无法读取光标所在行"
    end

    local cursor_col = cursor[2] + 1
    local search_from = 1
    while search_from <= #line do
        local start_col, end_col = line:find("%d+", search_from)
        if not start_col then
            break
        end

        if cursor_col >= start_col and cursor_col <= end_col then
            local timestamp = line:sub(start_col, end_col)
            local previous = start_col > 1 and line:sub(start_col - 1, start_col - 1) or ""
            local following = end_col < #line and line:sub(end_col + 1, end_col + 1) or ""
            if is_timestamp_adjacent_character(previous) or is_timestamp_adjacent_character(following) then
                return nil, "光标所在数字不是独立的时间戳"
            end
            return timestamp
        end

        search_from = end_col + 1
    end

    return nil, "光标未位于时间戳数字上"
end

local function convert_timestamp_at_cursor()
    local timestamp, err = get_timestamp_under_cursor()
    if not timestamp then
        vim.notify(err, vim.log.levels.WARN)
        return
    end

    show_timestamp_conversion(timestamp)
end

-- 只接受单行字符/行选区；块选区和跨行选区不对应单个时间戳。
local function get_visual_timestamp()
    local mode = vim.api.nvim_get_mode().mode
    if mode == "\22" then
        return nil, "暂不支持块选区，请选择单行时间戳"
    end
    if mode ~= "v" and mode ~= "V" then
        return nil, "请先选中一个时间戳"
    end

    local anchor = vim.fn.getpos("v")
    local cursor = vim.fn.getpos(".")
    if anchor[2] < 1 or cursor[2] < 1 then
        return nil, "无法获取可视选区"
    end
    if anchor[2] ~= cursor[2] then
        return nil, "暂不支持跨行选区，请只选中一个时间戳"
    end

    local line = vim.api.nvim_buf_get_lines(0, anchor[2] - 1, anchor[2], true)[1]
    if not line then
        return nil, "无法读取可视选区"
    end
    if mode == "V" then
        return trim_timestamp_text(line)
    end

    -- getpos() 的列号从 1 开始，且 Visual 选区的结束列包含在内。
    local first_col = math.min(anchor[3], cursor[3])
    local last_col = math.max(anchor[3], cursor[3])
    if first_col < 1 or last_col > #line then
        return nil, "无法读取可视选区"
    end

    return trim_timestamp_text(line:sub(first_col, last_col))
end

local function convert_visual_timestamp()
    local timestamp, err = get_visual_timestamp()
    if not timestamp then
        vim.notify(err, vim.log.levels.WARN)
        return
    end

    show_timestamp_conversion(timestamp)
end

-- 获取当前字符/行可视选区对应的整行范围，返回 Conform 使用的 (1, 0) 索引 range。
-- encoding 指 range 列坐标使用的字符编码；未指定时按 utf-16 计算。
local function get_visual_selection_line_range(encoding)
    local mode = vim.api.nvim_get_mode().mode
    if mode ~= "v" and mode ~= "V" then
        return nil
    end

    encoding = encoding or "utf-16"

    -- getpos() 返回的行号从 1 开始；锚点和光标方向可能相反，因此先归一化行范围。
    local anchor = vim.fn.getpos("v")
    local cursor = vim.fn.getpos(".")
    local start_row, end_row = anchor[2], cursor[2]
    if start_row > end_row then
        start_row, end_row = end_row, start_row
    end

    -- 当前行为整行范围格式化：起点在首行行首，终点在末行行尾。
    local end_line = vim.api.nvim_buf_get_lines(0, end_row - 1, end_row, true)[1] or ""
    local end_col = vim.str_byteindex(end_line, encoding, vim.str_utfindex(end_line, encoding))

    return {
        start = { start_row, 0 },
        ["end"] = { end_row, end_col },
    }
end

-- 复制内容并附加文件名与行号
-- path_type 见 resolve_path
local function copy_with_metadata(path_type)
    local buf_name = resolve_path(path_type)

    local lines = {}

    -- 获取选区行号范围
    local start_line, end_line
    if vim.api.nvim_get_mode().mode == "V" then -- 保持原有行为：仅可视行模式复制多行
        local range = get_visual_selection_line_range()
        if not range then
            vim.notify("无法获取当前可视选区范围", vim.log.levels.WARN)
            return
        end
        start_line = range.start[1]
        end_line = range["end"][1]
    else -- 普通模式或其他非行可视模式，复制光标所在行
        start_line = vim.fn.line(".")
        end_line = start_line
    end
    -- 提取文本并添加元数据
    local content = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
    for i, line in ipairs(content) do
        local line_num = start_line + i - 1
        table.insert(
            lines,
            -- 多行保持格式，单行去掉行首空白字符
            string.format("%s:[%d]:%s", buf_name, line_num, start_line ~= end_line and line or line:gsub("^%s+", ""))
        )
    end
    -- 写入系统剪贴板
    local joined = table.concat(lines, "\n")
    vim.notify("Copied " .. buf_name)
    copy_to_clipboard(joined)
    -- 如果是可视模式，退出
    if vim.fn.mode() == "v" or vim.fn.mode() == "V" then
        vim.api.nvim_input("<Esc>") -- 发送退出信号
    end
end
-- 将单行内选中的字符串当作文件打开
local function get_visual_selection()
    -- 获取当前选中的文本
    -- local start_pos = vim.fn.getpos("'<")
    -- local end_pos = vim.fn.getpos("'>")
    -- vim.notify("start_pos" .. start_pos[3] .. "end_pos" .. end_pos[3])
    -- local line = vim.fn.getline(start_pos[2])
    -- if start_pos[2] ~= end_pos[2] then
    --     vim.notify("selection spans multiple lines", vim.log.levels.WARN)
    --     return nil
    -- end
    -- return line:sub(start_pos[3], end_pos[3]):gsub("^%s*(.-)%s*$", "%1")
    --
    -- 通过寄存器捕获选中内容
    -- 解决选取标记失效问题
    vim.cmd('normal! "zy') -- 将选区内容存入 z 寄存器
    return vim.fn.getreg("z"):gsub("^%s*(.-)%s*$", "%1")
end

local function open_selected_file()
    local filename = get_visual_selection()
    if filename ~= nil and #filename > 0 then
        local stat = (vim.uv or vim.loop).fs_stat(filename)
        if not stat then
            vim.notify("File does not exist: " .. filename, vim.log.levels.WARN)
            return
        end

        if stat.type ~= "file" then
            vim.notify("Not a file: " .. filename, vim.log.levels.WARN)
            return
        end

        vim.cmd("edit " .. vim.fn.fnameescape(filename))
        vim.notify("Open " .. filename)
    end
end

-- diagnosic jump
-- severity 过滤需使用 { min = ..., max = ... } 形式，传数组会被当作无过滤
local function diagnostics_goto_prev()
    vim.diagnostic.jump({
        count = -1,
        float = true,
        wrap = false,
        severity = { min = vim.diagnostic.severity.WARN },
    })
end
local function diagnostics_goto_next()
    vim.diagnostic.jump({
        count = 1,
        float = true,
        wrap = false,
        severity = { min = vim.diagnostic.severity.WARN },
    })
end

local function check_tmux()
    return os.getenv("TMUX") ~= nil
end

-- 从 todo-comments 的运行时配置中选择并插入一个关键词
local function insert_todo_keyword()
    local ok, todo_config = pcall(require, "todo-comments.config")
    if not ok then
        vim.notify("todo-comments 插件未安装或尚未加载", vim.log.levels.WARN)
        return
    end

    local keyword_frequency = usage_frequency.load("todo-comments-keyword-frequency.json", {})
    if type(keyword_frequency) ~= "table" then
        keyword_frequency = {}
    end

    local keywords = vim.tbl_keys(todo_config.keywords)

    if #keywords == 0 then
        vim.notify("todo-comments 未配置关键词", vim.log.levels.WARN)
        return
    end

    table.sort(keywords, function(first, second)
        local first_frequency = tonumber(keyword_frequency[first]) or 0
        local second_frequency = tonumber(keyword_frequency[second]) or 0

        if first_frequency == second_frequency then
            return first < second
        end

        return first_frequency > second_frequency
    end)

    vim.ui.select(keywords, {
        prompt = "选择 todo-comments 关键词: ",
    }, function(keyword)
        if not keyword then
            return
        end

        keyword_frequency[keyword] = (tonumber(keyword_frequency[keyword]) or 0) + 1
        usage_frequency.save("todo-comments-keyword-frequency.json", keyword_frequency)

        local cursor = vim.api.nvim_win_get_cursor(0)
        local line = cursor[1] - 1
        local column = cursor[2]
        local current_line = vim.api.nvim_buf_get_lines(0, line, line + 1, false)[1] or ""
        local prefix = current_line:sub(1, column)
        local separator = ""

        -- todo-comments uses a word boundary before the keyword. Keep that
        -- boundary when inserting in the middle of an existing word.
        if vim.fn.match(prefix, [[\k$]]) >= 0 then
            separator = " "
        end

        vim.api.nvim_buf_set_text(0, line, column, line, column, {
            separator .. keyword .. ":",
        })
    end)
end

local function align_column()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local max_len = 0
    -- 获取最长行
    -- 注意：+1 必须在循环外累加。写在循环内会让每轮都 +1，
    -- n 行文件最终多出约 n 个尾随空格（同时触发 conform 的 trim_whitespace 与 git 空白 diff）
    for _, line in ipairs(lines) do
        max_len = math.max(max_len, #line)
    end
    max_len = max_len + 1

    -- 对不足长的行进行填充空格
    for i, line in ipairs(lines) do
        lines[i] = line .. string.rep(" ", max_len - #line)
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end
local function incoming_call_chain(max_depth)
    max_depth = max_depth or 20

    local bufnr = vim.api.nvim_get_current_buf()
    local position = vim.lsp.util.make_position_params(0, "utf-16")

    local function item_id(item)
        return ("%s:%d:%d"):format(item.uri, item.range.start.line, item.range.start.character)
    end

    local function walk(client, item, depth, prefix, ancestors, done)
        local id = item_id(item)
        local lines = {}

        if ancestors[id] then
            table.insert(lines, prefix .. item.name .. " (cycle)")
            return done(lines)
        end

        if depth >= max_depth then
            table.insert(lines, prefix .. item.name .. " (max depth)")
            return done(lines)
        end

        table.insert(lines, prefix .. item.name)
        local next_ancestors = vim.tbl_extend("force", {}, ancestors, { [id] = true })
        local finished = false
        local function finish()
            if finished then
                return
            end
            finished = true
            done(lines)
        end

        local sent = client:request("callHierarchy/incomingCalls", { item = item }, function(err, result)
            if err or type(result) ~= "table" then
                return finish()
            end

            local calls = result
            local pending = #calls

            if pending == 0 then
                return finish()
            end

            local branches = {}
            for index, call in ipairs(calls) do
                walk(client, call.from, depth + 1, prefix .. "  <- ", next_ancestors, function(branch)
                    branches[index] = branch
                    pending = pending - 1
                    if pending == 0 then
                        for _, child_lines in ipairs(branches) do
                            vim.list_extend(lines, child_lines)
                        end
                        finish()
                    end
                end)
            end
        end, bufnr)
        if not sent then
            finish()
        end
    end

    vim.lsp.buf_request(bufnr, "textDocument/prepareCallHierarchy", position, function(err, result, ctx)
        if err or not result or not result[1] then
            vim.notify("当前 LSP 不支持调用层级，或光标不在函数上", vim.log.levels.WARN)
            return
        end

        local client = vim.lsp.get_client_by_id(ctx.client_id)
        if not client then
            return
        end

        walk(client, result[1], 0, "", {}, function(result_lines)
            vim.schedule(function()
                vim.cmd("new")
                vim.bo.buftype = "nofile"
                vim.bo.bufhidden = "wipe"
                vim.bo.swapfile = false
                vim.bo.filetype = "text"
                vim.api.nvim_buf_set_lines(0, 0, -1, false, result_lines)
            end)
        end)
    end)
end

local M = {
    -- 拷贝当前文件所在目录
    copy_current_filepath = copy_current_filepath,
    -- 复制内容并附加文件名与行号
    copy_with_metadata = copy_with_metadata,
    -- 检查是否为tmux环境，用于lualine决定lualine-c是否显示全路径
    check_tmux = check_tmux,
    align_column = align_column,
    -- 获取当前的commit sha，用于查看对应提交
    get_line_commit = get_line_commit,
    -- 查看当前行所在的commit信息
    show_line_commit = show_line_commit,
    -- 对比当前行所在的commit与当前文件的差异
    git_diff_with_commit_sha = git_diff_with_commit_sha,
    -- 转换光标下或选中的 Unix 时间戳
    convert_timestamp_at_cursor = convert_timestamp_at_cursor,
    convert_visual_timestamp = convert_visual_timestamp,
    -- 将选中的字符串当做文件路径打开
    open_selected_file = open_selected_file,
    -- 诊断跳转
    diagnostic_goto_prev = diagnostics_goto_prev,
    diagnostic_goto_next = diagnostics_goto_next,
    -- 获取当前可视选区覆盖的整行范围
    get_visual_selection_line_range = get_visual_selection_line_range,
    -- 调用链
    incoming_call_chain = incoming_call_chain,
    -- 选择并插入 todo-comments 关键词
    insert_todo_keyword = insert_todo_keyword,
}

return M
