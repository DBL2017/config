-- 加载 WezTerm API，用于配置字体和快捷键操作。
local wezterm = require("wezterm")
local act = wezterm.action

local launch_menu = {
    {
        -- 本地桌面会话的菜单显示名称。
        label = "Desktop",
        -- 启动终端时使用的工作目录。
        cwd = "D:/UserData/blduan/Desktop",
    },
    {
        -- 菜单显示名称。
        label = "WSL Ubuntu-26.04",
        -- 使用 WSL 域启动终端。
        domain = { DomainName = "WSL:Ubuntu-26.04" },
    },
    {
        -- SSH 会话的菜单显示名称。
        label = "Ubuntu24",
        -- 启动 SSH 并连接到指定主机。
        args = { "ssh", "blduan@192.168.200.129" },
    },
}

local launch_menu_choices = {}
for index, item in ipairs(launch_menu) do
    table.insert(launch_menu_choices, {
        id = tostring(index),
        label = item.label,
    })
end

local function spawn_launch_menu_item_next_to_current(window, pane, id)
    if not id then
        return
    end

    local item = launch_menu[tonumber(id)]
    assert(item, "Invalid launch menu item: " .. tostring(id))

    local mux_window = window:mux_window()
    local current_index
    for _, tab_info in ipairs(mux_window:tabs_with_info()) do
        if tab_info.is_active then
            current_index = tab_info.index
            break
        end
    end
    assert(current_index ~= nil, "Unable to find the active tab index")

    mux_window:spawn_tab({
        args = item.args,
        cwd = item.cwd,
        domain = item.domain,
        set_environment_variables = item.set_environment_variables,
    })
    window:perform_action(act.MoveTab(current_index + 1), pane)
end

return {
    -- 按顺序选择字体：当前字体没有对应字形时，使用后备字体。
    -- weight 设置字体字重，例如 Regular、Medium 或 Bold。
    font = wezterm.font_with_fallback({
        -- 优先用于英文、数字和常用符号。
        { family = "JetBrains Mono", weight = "Regular" },
        -- 为中文等字符提供后备字形。
        { family = "LXGW WenKai Mono", weight = "Medium" },
    }),
    -- 中文字体备选方案；启用时请先注释上面的 font 配置。
    -- font = wezterm.font("Maple Mono NF CN Regular"),

    -- 字体大小，单位为磅。
    font_size = 13.0,
    -- 字符单元格宽度比例；1.00 使用默认宽度。
    cell_width = 1.00,
    -- 保留更多滚屏历史，便于查看较长的命令输出。
    scrollback_lines = 10000,

    -- 只有一个标签页时隐藏标签栏。
    hide_tab_bar_if_only_one_tab = true,

    -- 设置终端内容与窗口边缘的间距，单位为像素。
    window_padding = {
        left = 8,
        right = 8,
        top = 6,
        bottom = 6,
    },

    -- 窗口背景透明度：1.0 完全不透明，数值越低越透明。
    window_background_opacity = 0.9,

    -- 使用 GPU 加速渲染；Windows 上 WebGpu 可使用 DirectX 12。
    front_end = "WebGpu",

    -- 为终端程序设置 UTF-8 中文环境。
    set_environment_variables = {
        -- 默认语言和字符编码。
        LANG = "zh_CN.UTF-8",
        -- 字符分类及多字节字符处理所用的区域设置。
        LC_CTYPE = "zh_CN.UTF-8",
    },

    -- 自定义键盘快捷键。
    keys = {
        {
            -- 字母 L。
            key = "l",
            -- 同时按住 Ctrl 和 Shift。
            mods = "CTRL|SHIFT",
            -- 打开启动器菜单。
            action = wezterm.action.ShowLauncher,
        },
        {
            -- 字母 P。
            key = "p",
            -- 同时按住 Ctrl 和 Shift。
            mods = "CTRL|SHIFT",
            -- 选择启动项，并在当前标签页右侧打开新标签页。
            action = act.InputSelector({
                title = "选择启动项",
                choices = launch_menu_choices,
                action = wezterm.action_callback(spawn_launch_menu_item_next_to_current),
            }),
        },
        {
            -- 左方向键。
            key = "LeftArrow",
            -- 同时按住 Shift 和 Alt。
            mods = "SHIFT|ALT",
            -- 将当前标签页左移一位。
            action = wezterm.action.MoveTabRelative(-1),
        },
        {
            -- 右方向键。
            key = "RightArrow",
            -- 同时按住 Shift 和 Alt。
            mods = "SHIFT|ALT",
            -- 将当前标签页右移一位。
            action = wezterm.action.MoveTabRelative(1),
        },
    },

    -- 注册可从 WezTerm 中启动的 WSL 发行版。
    wsl_domains = {
        {
            -- WezTerm 中使用的域名称。
            name = "WSL:Ubuntu-26.04",
            -- 对应已安装的 WSL 发行版名称。
            distribution = "Ubuntu-26.04",
        },
    },
    default_domain = "WSL:Ubuntu-26.04",

    -- 在启动器菜单中显示的终端会话。
    launch_menu = launch_menu,
}
