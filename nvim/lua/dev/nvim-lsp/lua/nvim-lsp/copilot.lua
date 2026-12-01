local lsp_server = require("nvim-lsp.lsp_server")

local M = {}

-- Copilot 模块独立保存启用状态；options 引用与 config.options 是同一张表，
-- 所以命令修改 copilot 字段后，init.lua 中读取到的状态也会同步更新。
local nvim_lsp_options

-- 独立 augroup 让 Copilot 的关闭操作只清理自己的后续附着回调。
local copilot_augroup = vim.api.nvim_create_augroup("NvimLspCopilotAutoAttach", { clear = true })

function M.setup(options)
    if type(options) ~= "table" or type(options.copilot) ~= "boolean" then
        vim.notify("nvim-lsp: Copilot setup requires a boolean copilot option", vim.log.levels.WARN)
        return false
    end

    nvim_lsp_options = options
    vim.api.nvim_clear_autocmds({ group = copilot_augroup })
    return true
end

local function is_enabled()
    return nvim_lsp_options ~= nil and nvim_lsp_options.copilot == true
end

-- 此入口只附着 Copilot，不参与普通 filetype 服务器的选择。
local function attach_copilot_buffer(bufnr, silent)
    return lsp_server.attach_server(bufnr, "copilot", silent)
end

-- 启用时扫描当前已加载 buffer；特殊 buffer 计入 skipped，不为每个失败项重复弹通知。
local function attach_copilot_to_loaded_buffers()
    local results = {
        success = 0,
        failed = 0,
        skipped = 0,
    }

    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
            results.skipped = results.skipped + 1
        elseif vim.api.nvim_buf_get_name(bufnr) == "" or vim.bo[bufnr].filetype == "" then
            results.skipped = results.skipped + 1
        elseif attach_copilot_buffer(bufnr, true) then
            results.success = results.success + 1
        else
            results.failed = results.failed + 1
        end
    end

    local total = results.success + results.failed + results.skipped
    vim.notify(
        string.format(
            "Copilot enabled for this session: %d buffer(s), %d attached, %d failed, %d skipped",
            total,
            results.success,
            results.failed,
            results.skipped
        ),
        results.failed > 0 and vim.log.levels.WARN or vim.log.levels.INFO
    )
    return results
end

-- 启用 Copilot：先登记后续 FileType 回调，再扫描当前 buffer。
-- 重复启用会替换同一 augroup 的回调；attach_server() 会复用已有 client。
function M.enable_copilot()
    if not nvim_lsp_options then
        vim.notify("nvim-lsp: setup must be called before enabling Copilot", vim.log.levels.WARN)
        return false
    end

    nvim_lsp_options.copilot = true
    vim.api.nvim_clear_autocmds({ group = copilot_augroup })
    vim.api.nvim_create_autocmd("FileType", {
        group = copilot_augroup,
        desc = "Attach Copilot to filetype buffers for this session",
        callback = function(args)
            local bufnr = args.buf
            if not is_enabled() or not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
                return
            end

            if vim.api.nvim_buf_get_name(bufnr) ~= "" and vim.bo[bufnr].filetype ~= "" then
                attach_copilot_buffer(bufnr)
            end
        end,
    })

    return attach_copilot_to_loaded_buffers()
end

-- 关闭 Copilot 只停止 Copilot clients，不执行账号 sign-out，也不影响普通语言服务器。
function M.disable_copilot()
    if nvim_lsp_options then
        nvim_lsp_options.copilot = false
    end
    vim.api.nvim_clear_autocmds({ group = copilot_augroup })

    -- 先收集 client 再停止，避免停止期间 client 列表发生变化。
    local clients = {}
    for _, client in ipairs(vim.lsp.get_clients()) do
        if lsp_server.is_copilot_client(client) then
            table.insert(clients, client)
        end
    end
    for _, client in ipairs(clients) do
        client:stop()
    end

    vim.notify(string.format("Copilot disabled; stopped %d client(s)", #clients), vim.log.levels.INFO)
    return #clients
end

return M
