local M = {}

-- 服务器配置和 client 启动机制集中在此模块，供普通 LSP 与 Copilot 共用。
-- 本模块不依赖 lsp.lua 或 copilot.lua，避免两个功能模块互相 require 形成环。
M.servers = {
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
            },
            init_options = {
                clangdFileStatus = true,
                usePlaceholders = true,
                completeUnimported = true,
                semanticHighlighting = true,
                InlayHints = {
                    Enabled = true,
                    Designators = true,
                    ParameterNames = true,
                    DeducedTypes = true,
                    BlockEnd = false,
                    DefaultArguments = false,
                    TypeNameLimit = 24,
                },
            },
        },
    },
    lua_ls = {
        config = {
            name = "lua-language-server",
            filetypes = { "lua" },
            root_markers = { "stylua.toml", ".git", ".luarc.json" },
            cmd = { "lua-language-server" },
            settings = {
                Lua = {
                    hint = {
                        enable = true,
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
    -- Copilot 保留在统一服务器表中，以便复用启动逻辑；候选选择会将它排除。
    copilot = {
        config = {
            name = "copilot",
            -- 空 filetypes 表示可跨文件类型使用，不代表普通 LSP 的通用候选。
            filetypes = {},
            root_markers = { ".git" },
            -- client.name 是 "copilot"，实际可执行文件是 copilot-language-server。
            cmd = { "copilot-language-server", "--stdio" },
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
                    version = "1.0.0",
                },
            },
        },
    },
    bashls = {
        config = {
            name = "bash-language-server",
            filetypes = { "bash", "sh" },
            root_markers = { ".git" },
            cmd = { "bash-language-server", "start" },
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
    -- 可在此添加其他语言服务器；Copilot 仍由 copilot.lua 独立控制生命周期。
}

-- client/server 的命名可能与注册键不同，因此使用同一规则集中识别 Copilot。
function M.is_copilot_name(name)
    return type(name) == "string" and name:lower():find("copilot", 1, true) ~= nil
end

function M.is_copilot_client(client)
    return type(client) == "table" and M.is_copilot_name(client.name)
end

function M.is_copilot_server(server_name, server_config)
    local entry = server_config or M.servers[server_name]
    local config = type(entry) == "table" and entry.config or nil
    local name = type(config) == "table" and config.name or server_name
    return M.is_copilot_name(name)
end

-- filetype 选择只返回普通语言服务器，避免 filetypes={} 的 Copilot 抢占候选。
function M.get_lsp_for_filetype(filetype)
    local ft = filetype or vim.bo.filetype

    for server_name, server_config in pairs(M.servers) do
        local config = server_config.config
        local filetypes = config.filetypes or {}
        if
            not M.is_copilot_server(server_name, server_config)
            and #filetypes > 0
            and vim.tbl_contains(filetypes, ft)
        then
            return server_name
        end
    end

    for server_name, server_config in pairs(M.servers) do
        local filetypes = server_config.config.filetypes or {}
        if not M.is_copilot_server(server_name, server_config) and #filetypes == 0 then
            return server_name
        end
    end

    return nil
end

-- 普通 LSP 和 Copilot 共用同一套 buffer 前置条件，避免在无效 buffer 上调用启动 API。
function M.is_attachable_buffer(bufnr, silent)
    if
        type(bufnr) ~= "number"
        or bufnr % 1 ~= 0
        or not vim.api.nvim_buf_is_valid(bufnr)
        or not vim.api.nvim_buf_is_loaded(bufnr)
    then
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

local function supports_filetype(server_config, filetype)
    local filetypes = server_config.config.filetypes or {}
    return #filetypes == 0 or vim.tbl_contains(filetypes, filetype)
end

-- 通用附着入口负责命令检查、workspace 根目录解析、client 复用和进程启动。
-- server_name 是 M.servers 的键；silent 用于批量调用时抑制逐 buffer 通知。
function M.attach_server(bufnr, server_name, silent)
    if type(server_name) ~= "string" then
        if not silent then
            vim.notify("LSP server name must be a string", vim.log.levels.WARN)
        end
        return false
    end

    local server_config = M.servers[server_name]
    if not server_config or type(server_config.config) ~= "table" then
        if not silent then
            vim.notify("LSP server not configured: " .. server_name, vim.log.levels.WARN)
        end
        return false
    end

    if not M.is_attachable_buffer(bufnr, silent) then
        return false
    end

    local config = server_config.config
    local cmd = config.cmd
    -- 检查实际可执行文件，而不是配置键或 LSP client.name。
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

    -- 同一 server、同一 root_dir 的 client 可跨 buffer 复用，避免重复启动进程。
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

    -- 继续优先使用 blink.cmp，其次 nvim-cmp；两者均不可用时使用 Neovim 默认能力。
    local has_cmp, cmp = pcall(require, "cmp_nvim_lsp")
    local has_blink, blink = pcall(require, "blink.cmp")
    if has_blink then
        client_config.capabilities = blink.get_lsp_capabilities()
    elseif has_cmp then
        client_config.capabilities = cmp.default_capabilities()
    else
        client_config.capabilities = vim.lsp.protocol.make_client_capabilities()
    end

    -- 共享的 on_attach 保留现有行为：启用支持的 inlay hint，并设置 buffer 级跳转键位。
    client_config.on_attach = function(client, attached_bufnr)
        -- if client:supports_method("textDocument/inlayHint") then
        --     vim.lsp.inlay_hint.enable(true, { bufnr = attached_bufnr })
        -- end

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
    end

    if not silent then
        vim.notify("Failed to start LSP client", vim.log.levels.WARN)
    end
    return false
end

return M
