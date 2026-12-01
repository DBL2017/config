local M = {}

-- setup() 传入的共享配置表；Copilot 开关由其中的 copilot 字段统一管理。
local nvim_lsp_options
-- 单独的 augroup 让禁用操作只清理 Copilot 的后续附着回调。
local copilot_augroup = vim.api.nvim_create_augroup("NvimLspCopilotAutoAttach", { clear = true })

-- 接收 config.options 的同一张表供会话命令更新，避免维护与 copilot 字段分离的第二份状态。
function M.setup(options)
    if type(options) ~= "table" or type(options.copilot) ~= "boolean" then
        vim.notify("nvim-lsp: setup requires a boolean copilot option", vim.log.levels.WARN)
        return false
    end

    nvim_lsp_options = options
    return true
end

-- 定义语言服务器
M.lsp_servers = {
    clangd = {
        config = {
            name = "clangd",
            filetypes = { "c", "cpp", "objc", "objcpp", "h", "hpp" },
            root_markers = { "compile_commands.json", ".git", "CMakeLists.txt" },
            cmd = {
                "clangd",
                "--background-index",
                "--completion-style=detailed",
                "--function-arg-placeholders",
                "--header-insertion=never",
                "--clang-tidy",
            }, -- 添加常用参数
            init_options = {
                clangdFileStatus = true, -- 显示文件状态
                usePlaceholders = true,
                completeUnimported = true,
                semanticHighlighting = true,
                -- 重点：Inlay Hints 配置
                InlayHints = {
                    Enabled = true, -- 全局启用内联提示
                    Designators = true, -- 显示设计器提示（如结构体字段名）
                    ParameterNames = true, -- 显示函数参数名
                    DeducedTypes = true, -- 显示自动推导的类型
                    BlockEnd = false, -- 不显示代码块结束提示
                    DefaultArguments = false, -- 不显示默认参数提示
                    TypeNameLimit = 24, -- 类型名称最大长度限制
                },
            },
        },
    },
    lua_ls = {
        config = {
            name = "lua-language-server",
            filetypes = { "lua" },
            root_markers = { "stylua.toml", ".git", ".luarc.json" },
            cmd = {
                "lua-language-server",
            },
            settings = {
                Lua = {
                    hint = {
                        enable = true, -- necessary
                    },
                    runtime = "LuaJIT",
                    diagnostics = {
                        globals = { "vim" },
                    },
                    workspace = {
                        library = vim.api.nvim_get_runtime_file("", true),
                    },
                    telemetry = {
                        enable = false,
                    },
                },
            },
        },
    },
    copilot = {
        config = {
            name = "copilot",
            -- empty filetypes => treat as global/completion provider for all filetypes
            filetypes = {},
            root_markers = { ".git" },
            -- client.name 是 "copilot"，实际可执行文件是 copilot-language-server；PATH 中需要能找到后者。
            cmd = { "copilot-language-server", "--stdio" }, -- 注意只保留一个 --stdio
            settings = {
                ["github-enterprise"] = {
                    uri = nil,
                },
                http = {
                    proxy = nil,
                    proxyStrictSSL = nil,
                },
                copilot = {
                    enable = true,
                    suggestion = { enable = false },
                    panel = { enable = true },
                },
            },
            init_options = {
                editorInfo = {
                    name = "neovim",
                    version = vim.version().major .. "." .. vim.version().minor .. "." .. vim.version().patch,
                },
                editorPluginInfo = {
                    name = "copilot.nvim",
                    version = "1.0.0", -- 可以根据实际插件版本调整
                },
            },
        },
    },
    bashls = {
        config = {
            name = "bash-language-server",
            filetypes = { "bash", "sh" },
            root_markers = { ".git" },
            cmd = {
                "bash-language-server",
                "start",
            },
            settings = {
                bashIde = {
                    globPattern = "*@(.sh|.inc|.bash|.command)",
                },
            },
        },
    },
    pyright = {
        config = {
            name = "pyright-langserver",
            filetypes = {
                "python",
                "py",
            },
            root_markers = {
                "pyproject.toml",
                "setup.py",
                "setup.cfg",
                "requirements.txt",
                "Pipfile",
                "pyrightconfig.json",
                ".git",
            },
            cmd = { "pyright-langserver", "--stdio" },
            settings = {
                python = {
                    analysis = {
                        autoSearchPaths = true,
                        diagnosticMode = "openFilesOnly",
                        useLibraryCodeForTypes = true,
                    },
                },
            },
        },
    },
    -- 可扩展其他语言...
}

-- 是否配置copilot启用
local function is_copilot_enabled()
    return nvim_lsp_options ~= nil and nvim_lsp_options.copilot == true
end

-- 按 client/server 名称识别 Copilot；忽略大小写并使用普通子串匹配，以兼容不同命名方式。
local function is_copilot_name(name)
    return type(name) == "string" and name:lower():find("copilot", 1, true) ~= nil
end

-- 配置键与 LSP client 名可能不同；优先按配置声明的 client name 判断，未配置时回退到注册键。
local function is_copilot_server(server_name, server_config)
    local name = server_config.config.name or server_name
    return is_copilot_name(name)
end

-- 这里只选择常规语言服务器：先匹配显式声明的 filetypes，再回退到通用服务器。
-- Copilot 提供跨 filetype 的 inline completion，不应占据唯一的语言服务器候选；
-- 启用会话开关后，它会在 attach_buffer() 中单独附着，因此可与 lua_ls 等服务器并存。
function M.get_lsp_for_filetype(filetype)
    local ft = filetype or vim.bo.filetype
    -- 首先查找显式声明支持该 filetype 的服务器
    for server_name, server_config in pairs(M.lsp_servers) do
        local fts = server_config.config.filetypes or {}
        if not is_copilot_server(server_name, server_config) and #fts > 0 and vim.tbl_contains(fts, ft) then
            return server_name
        end
    end
    -- 回退到未声明 filetypes 的通用语言服务器；Copilot 由会话开关单独管理。
    for server_name, server_config in pairs(M.lsp_servers) do
        local fts = server_config.config.filetypes or {}
        if not is_copilot_server(server_name, server_config) and #fts == 0 then
            return server_name
        end
    end
    return nil
end

function M.start_lsp()
    local bufnr = vim.api.nvim_get_current_buf()
    if vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_is_loaded(bufnr) then
        local buf_name = vim.api.nvim_buf_get_name(bufnr)
        local filetype = vim.bo[bufnr].filetype

        if buf_name ~= "" and filetype ~= "" then
            M.attach_buffer(bufnr)
        end
    end
end

-- 安全关闭当前buffer关联的所有client
function M.stop_lsp()
    local bufnr = vim.api.nvim_get_current_buf()

    local clients = vim.lsp.get_clients({
        bufnr = bufnr,
    })

    for _, client in ipairs(clients) do
        client:stop()
    end

    vim.notify(
        string.format("Current buffer attached %d client(s), stopped %d", #clients, #clients),
        vim.log.levels.INFO
    )
end

local function supports_filetype(server_config, filetype)
    -- 空列表表示不限制 filetype；非空列表则要求当前类型显式列在其中。
    local filetypes = server_config.config.filetypes or {}
    return #filetypes == 0 or vim.tbl_contains(filetypes, filetype)
end

local function attach_server(bufnr, server_name, silent)
    local server_config = M.lsp_servers[server_name]
    if not server_config then
        if not silent then
            vim.notify("LSP server not configured: " .. server_name, vim.log.levels.WARN)
        end
        return false
    end

    local config = server_config.config
    local cmd = config.cmd
    -- cmd 可以是可执行文件字符串或 argv 表；executable() 需要检查真正启动的程序，
    -- 不能假定它与配置键或 LSP client.name 相同（Copilot 的 client.name 是 "copilot"）。
    local executable = type(cmd) == "table" and cmd[1] or cmd
    if type(executable) ~= "string" or executable == "" then
        if not silent then
            vim.notify("LSP command is not configured for " .. server_name, vim.log.levels.WARN)
        end
        return false
    end

    if vim.fn.executable(executable) == 0 then
        if not silent then
            vim.notify(server_name .. " executable is not available: " .. executable, vim.log.levels.WARN)
        end
        return false
    end

    local buf_path = vim.api.nvim_buf_get_name(bufnr)
    if buf_path == "" then
        if not silent then
            vim.notify("Buffer has no file path", vim.log.levels.WARN)
        end
        return false
    end

    local root_marker
    local root_markers = config.root_markers or {}
    if #root_markers > 0 then
        root_marker = vim.fs.find(root_markers, {
            upward = true,
            path = vim.fs.dirname(buf_path),
        })[1]
    end
    local root_dir = root_marker and vim.fs.dirname(root_marker) or vim.fn.getcwd()
    local filetype = vim.bo[bufnr].filetype
    if not supports_filetype(server_config, filetype) then
        if not silent then
            vim.notify(server_name .. " does not support filetype: " .. filetype, vim.log.levels.WARN)
        end
        return false
    end

    local client_name = config.name or server_name
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        if client.name == client_name then
            return true
        end
    end

    -- 当前 buffer 没有同名 client 时，再查找同一 server、同一 root_dir 的现有进程。
    -- 找到后只把当前 buffer 附着上去，让同一 workspace 共用 client，避免重复启动。
    for _, client in ipairs(vim.lsp.get_clients()) do
        if client.name == client_name and client.config.root_dir == root_dir then
            vim.lsp.buf_attach_client(bufnr, client.id)
            if not silent then
                vim.notify("Attached to existing " .. server_name .. " client", vim.log.levels.INFO)
            end
            return true
        end
    end

    local client_config = vim.deepcopy(config)
    client_config.root_dir = root_dir

    local has_cmp, cmp = pcall(require, "cmp_nvim_lsp")
    local has_blink, blink = pcall(require, "blink.cmp")

    if has_blink then
        client_config.capabilities = blink.get_lsp_capabilities()
    elseif has_cmp then
        client_config.capabilities = cmp.default_capabilities()
    else
        client_config.capabilities = vim.lsp.protocol.make_client_capabilities()
    end

    client_config.on_attach = function(client, attached_bufnr)
        if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = attached_bufnr })
        end

        -- 这里增加快捷键的作用在于buffer内部跳转
        local bufopts = { noremap = true, silent = true, buffer = attached_bufnr }
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, bufopts)
    end

    local client_id = vim.lsp.start(client_config, { bufnr = bufnr })
    if client_id then
        if not silent then
            vim.notify("Started " .. server_name .. " client and attached", vim.log.levels.INFO)
        end
        return true
    else
        if not silent then
            vim.notify("Failed to start LSP client", vim.log.levels.WARN)
        end
        return false
    end
end

-- 统一校验手动和自动附着的前置条件：buffer 必须已加载、有文件名且已设置 filetype。
-- silent=true 时只返回失败状态，由批量调用者汇总，避免为每个特殊 buffer 重复提示。
local function is_attachable_buffer(bufnr, silent)
    if not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
        if not silent then
            vim.notify("Buffer is not valid or loaded", vim.log.levels.WARN)
        end
        return false
    end

    if vim.bo[bufnr].filetype == "" then
        if not silent then
            vim.notify("Buffer has no filetype", vim.log.levels.WARN)
        end
        return false
    end

    if vim.api.nvim_buf_get_name(bufnr) == "" then
        if not silent then
            vim.notify("Buffer has no file path", vim.log.levels.WARN)
        end
        return false
    end

    return true
end

-- 只为单个 buffer 附着 Copilot，不启动该 filetype 的普通语言服务器。
-- attach_server() 负责检查可执行文件、复用同 root 的 client，并返回附着结果。
local function attach_copilot_buffer(bufnr, silent)
    if not is_attachable_buffer(bufnr, silent) then
        return false
    end
    return attach_server(bufnr, "copilot", silent)
end

-- 为启用命令处理当前已加载的 buffer；跳过特殊 buffer，并只走 Copilot 附着路径。
-- 返回成功、失败、跳过数量，统一通知结果，避免逐 buffer 输出重复消息。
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

-- 在当前 Neovim 会话启用 Copilot：附着现有 buffer，并为后续 FileType 事件注册 Copilot-only 回调。
-- 重复调用会重新检查现有 buffer；attach_server() 会复用已附着或同 root 的 client，避免重复启动。
function M.enable_copilot()
    if not nvim_lsp_options then
        vim.notify("nvim-lsp: setup must be called before enabling Copilot", vim.log.levels.WARN)
        return false
    end

    nvim_lsp_options.copilot = true
    vim.api.nvim_clear_autocmds({ group = copilot_augroup })
    -- FileType 在类型识别后触发，因此新 buffer 只附着 Copilot，不影响普通 LSP 的自动附着设置。
    vim.api.nvim_create_autocmd("FileType", {
        group = copilot_augroup,
        desc = "Attach Copilot to filetype buffers for this session",
        callback = function(args)
            local bufnr = args.buf
            if
                not is_copilot_enabled()
                or not vim.api.nvim_buf_is_valid(bufnr)
                or not vim.api.nvim_buf_is_loaded(bufnr)
            then
                return
            end
            if vim.api.nvim_buf_get_name(bufnr) ~= "" and vim.bo[bufnr].filetype ~= "" then
                attach_copilot_buffer(bufnr)
            end
        end,
    })

    return attach_copilot_to_loaded_buffers()
end

-- 在当前会话禁用 Copilot：停止未来附着并请求关闭现有 Copilot clients，不会执行 sign-out。
function M.disable_copilot()
    -- 先关掉状态并清除回调，再停止客户端，避免关闭过程中又有新 buffer 启动 Copilot。
    if nvim_lsp_options then
        nvim_lsp_options.copilot = false
    end
    vim.api.nvim_clear_autocmds({ group = copilot_augroup })

    -- 先收集客户端再逐个停止，避免停止过程中 get_clients() 的结果发生变化。
    -- 仅停止 Copilot LSP client；普通语言服务器和 :Copilot auth 的认证状态不受影响。
    local clients = {}
    for _, client in ipairs(vim.lsp.get_clients()) do
        if is_copilot_name(client.name) then
            table.insert(clients, client)
        end
    end
    for _, client in ipairs(clients) do
        client:stop()
    end

    vim.notify(string.format("Copilot disabled; stopped %d client(s)", #clients), vim.log.levels.INFO)
    return #clients
end

function M.attach_buffer(bufnr, silent)
    local bufnr = bufnr or vim.api.nvim_get_current_buf()
    if not is_attachable_buffer(bufnr, silent) then
        return false
    end
    local filetype = vim.bo[bufnr].filetype

    -- 这里只把非 Copilot client 视作常规语言服务器；已有 Copilot 不应跳过 filetype 服务器选择。
    local real_clients = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
        if not is_copilot_name(client.name) then
            table.insert(real_clients, client)
        end
    end

    -- 按 filetype 选择常规语言服务器；启用 Copilot 时，无匹配项也允许 Copilot-only buffer。
    local language_server_ok = #real_clients > 0
    if #real_clients == 0 then
        local server_name = M.get_lsp_for_filetype(filetype)
        if server_name then
            language_server_ok = attach_server(bufnr, server_name, silent)
        elseif is_copilot_enabled() then
            language_server_ok = true
        elseif not silent then
            vim.notify("No LSP server configured for filetype: " .. filetype, vim.log.levels.WARN)
        end
    end

    -- 会话开关启用时才附着 Copilot；关闭时不会影响 filetype 对应的语言服务器。
    local copilot_ok = not is_copilot_enabled() or attach_server(bufnr, "copilot", silent)
    return language_server_ok and copilot_ok
end
-- 为所有buffer附加LSP
function M.attach_all()
    local buffers = vim.api.nvim_list_bufs()
    local results = {
        success = 0,
        failed = 0,
        skipped = 0,
        details = {},
    }

    for _, bufnr in ipairs(buffers) do
        if vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_is_loaded(bufnr) then
            local buf_name = vim.api.nvim_buf_get_name(bufnr)
            local filetype = vim.bo[bufnr].filetype

            -- 跳过特殊buffer
            if buf_name == "" or filetype == "" then
                results.skipped = results.skipped + 1
            else
                local success = M.attach_buffer(bufnr, true)

                if success then
                    results.success = results.success + 1
                else
                    results.failed = results.failed + 1
                end
            end
        else
            results.skipped = results.skipped + 1
        end
    end

    -- 生成报告
    local total = results.success + results.failed + results.skipped
    local message = string.format(
        "Attached LSP to %d buffer(s): %d success, %d failed, %d skipped",
        total,
        results.success,
        results.failed,
        results.skipped
    )
    vim.notify(message, vim.log.levels.INFO)
    return results
end

function M.detach_buffer(bufnr)
    local bufnr = bufnr or vim.api.nvim_get_current_buf()

    local clients = vim.lsp.get_clients({
        bufnr = bufnr,
    })

    local detached = 0

    for _, client in ipairs(clients) do
        vim.lsp.buf_detach_client(bufnr, client.id)

        detached = detached + 1

        vim.schedule(function()
            local current = vim.lsp.get_client_by_id(client.id)

            if current and current.attached_buffers and vim.tbl_isempty(current.attached_buffers) then
                -- 不传 force：先发 shutdown/exit 优雅退出，超时后 Neovim 自行强杀。
                -- clangd 的 --background-index 需要这段时间把索引落盘。
                current:stop()
            end
        end)
    end

    return detached
end

function M.detach_current(bufnr)
    local bufnr = bufnr or vim.api.nvim_get_current_buf()

    local detached = M.detach_buffer(bufnr)

    if detached > 0 then
        vim.notify(string.format("Detached %d LSP client(s) from current buffer", detached), vim.log.levels.INFO)
    else
        vim.notify("No LSP clients attached to current buffer", vim.log.levels.INFO)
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
        string.format("Detached LSP from %d buffer(s), total %d client(s)", #affected_buffers, total_detached),
        vim.log.levels.INFO
    )

    return total_detached, affected_buffers
end

-- 分离除当前buffer外的所有buffer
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

    vim.notify(string.format("Detached LSP from %d other buffer(s)", #affected_buffers), vim.log.levels.INFO)

    return total_detached, affected_buffers
end
return M
