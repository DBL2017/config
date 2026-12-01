local lsp_server = require("nvim-lsp.lsp_server")

local M = {}

-- 普通 LSP 的自动附着使用独立 augroup；重复 setup 时先清理旧回调，避免累积注册。
local auto_attach_augroup = vim.api.nvim_create_augroup("NvimLspAutoAttach", { clear = true })

-- 初始化普通 LSP 模块。Copilot 选项由 copilot.lua 管理，本模块只读取 auto_attach。
function M.setup(options)
    if type(options) ~= "table" then
        vim.notify("nvim-lsp: LSP setup expects an options table", vim.log.levels.WARN)
        return false
    end
    if options.auto_attach ~= nil and type(options.auto_attach) ~= "boolean" then
        vim.notify("nvim-lsp: auto_attach option must be a boolean", vim.log.levels.WARN)
        return false
    end

    vim.api.nvim_clear_autocmds({ group = auto_attach_augroup })
    if options.auto_attach then
        vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
            group = auto_attach_augroup,
            desc = "Attach regular LSP clients to read and new-file buffers",
            callback = function(args)
                M.attach_buffer(args.buf)
            end,
        })

        -- Lazy loading can happen after startup buffers have already emitted BufRead.
        for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
            if
                lsp_server.is_attachable_buffer(bufnr, true)
                and lsp_server.get_lsp_for_filetype(vim.bo[bufnr].filetype)
            then
                M.attach_buffer(bufnr)
            end
        end
    end

    return true
end

-- 查询入口保留在 lsp.lua，实际候选选择和 Copilot 排除规则统一由服务器模块处理。
function M.get_lsp_for_filetype(filetype)
    return lsp_server.get_lsp_for_filetype(filetype)
end

function M.start_lsp()
    local bufnr = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_is_loaded(bufnr) then
        M.attach_buffer(bufnr)
    end
end

-- 停止当前 buffer 上的普通 LSP clients；Copilot 的生命周期由 copilot.lua 管理。
function M.stop_lsp()
    local clients = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = vim.api.nvim_get_current_buf() })) do
        if not lsp_server.is_copilot_client(client) then
            table.insert(clients, client)
        end
    end

    for _, client in ipairs(clients) do
        client:stop()
    end

    vim.notify(string.format("Current buffer regular LSP clients stopped: %d", #clients), vim.log.levels.INFO)
    return #clients
end

-- 单 buffer 附着只选择常规语言服务器。已存在的 Copilot client 不算作语言服务器，
-- 因此不会阻止后续按 filetype 选择 clangd、lua_ls 等 server。
function M.attach_buffer(bufnr, silent)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    if not lsp_server.is_attachable_buffer(bufnr, silent) then
        return false
    end

    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        if not lsp_server.is_copilot_client(client) then
            return true
        end
    end

    local filetype = vim.bo[bufnr].filetype
    local server_name = lsp_server.get_lsp_for_filetype(filetype)
    if not server_name then
        if not silent then
            vim.notify("No regular LSP server configured for filetype: " .. filetype, vim.log.levels.WARN)
        end
        return false
    end

    return lsp_server.attach_server(bufnr, server_name, silent)
end

-- 批量附着仅统计普通 LSP；Copilot 的结果由其自身启用流程独立报告。
function M.attach_all()
    local results = {
        success = 0,
        failed = 0,
        skipped = 0,
        details = {},
    }

    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
            results.skipped = results.skipped + 1
        elseif vim.api.nvim_buf_get_name(bufnr) == "" or vim.bo[bufnr].filetype == "" then
            results.skipped = results.skipped + 1
        elseif M.attach_buffer(bufnr, true) then
            results.success = results.success + 1
        else
            results.failed = results.failed + 1
        end
    end

    local total = results.success + results.failed + results.skipped
    vim.notify(
        string.format(
            "Attached regular LSP to %d buffer(s): %d success, %d failed, %d skipped",
            total,
            results.success,
            results.failed,
            results.skipped
        ),
        vim.log.levels.INFO
    )
    return results
end

-- 只从 buffer 分离普通 LSP client。最后一个 buffer 分离后，排队优雅关闭该 client。
function M.detach_buffer(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()

    local clients = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        if not lsp_server.is_copilot_client(client) then
            table.insert(clients, client)
        end
    end

    for _, client in ipairs(clients) do
        vim.lsp.buf_detach_client(bufnr, client.id)

        vim.schedule(function()
            local current = vim.lsp.get_client_by_id(client.id)
            if current and current.attached_buffers and vim.tbl_isempty(current.attached_buffers) then
                -- 不传 force：给 server 发送 shutdown/exit；超时后由 Neovim 处理强制关闭。
                current:stop()
            end
        end)
    end

    return #clients
end

function M.detach_current(bufnr)
    local detached = M.detach_buffer(bufnr)

    if detached > 0 then
        vim.notify(
            string.format("Detached %d regular LSP client(s) from current buffer", detached),
            vim.log.levels.INFO
        )
    else
        vim.notify("No regular LSP clients attached to current buffer", vim.log.levels.INFO)
    end

    return detached
end

function M.detach_all()
    local total_detached = 0
    local affected_buffers = {}

    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_is_loaded(bufnr) then
            local detached = M.detach_buffer(bufnr)
            if detached > 0 then
                total_detached = total_detached + detached
                table.insert(affected_buffers, bufnr)
            end
        end
    end

    vim.notify(
        string.format("Detached regular LSP from %d buffer(s), total %d client(s)", #affected_buffers, total_detached),
        vim.log.levels.INFO
    )

    return total_detached, affected_buffers
end

-- 分离除当前 buffer 外的普通 LSP clients，不影响 Copilot 的独立附着状态。
function M.detach_others()
    local current_buf = vim.api.nvim_get_current_buf()
    local total_detached = 0
    local affected_buffers = {}

    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        if bufnr ~= current_buf and vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_is_loaded(bufnr) then
            local detached = M.detach_buffer(bufnr)
            if detached > 0 then
                total_detached = total_detached + detached
                table.insert(affected_buffers, bufnr)
            end
        end
    end

    vim.notify(string.format("Detached regular LSP from %d other buffer(s)", #affected_buffers), vim.log.levels.INFO)

    return total_detached, affected_buffers
end

return M
