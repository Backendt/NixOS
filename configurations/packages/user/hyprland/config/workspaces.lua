local mainMod = "SUPER"

local workspaces = {
-- BE layout key, Keypad key, Bound monitor
    {"ampersand", "KP_End"},
    {"eacute", "KP_Down"},
    {"quotedbl", "KP_Next"},
    {"apostrophe", "KP_Left"},
    {"parenleft", "KP_Begin"},
    {"section", "KP_Right"},
    {"egrave", "KP_Home", "eDP-1"},
    {"exclam", "KP_Up", "eDP-1"},
    {"ccedilla", "KP_Prior", "eDP-1"},
    {"agrave", "KP_Insert", "eDP-1"}
}

local superWorkspaceAmount = 10

-- Super-workspace is derived from the active workspace, so every way of switching keeps it right
local function current_super_workspace()
    local workspace = hl.get_active_workspace()
    -- Special workspaces have negative ids
    if not workspace or workspace.id < 1 then return 1 end
    return math.floor((workspace.id - 1) / #workspaces) + 1
end

local function get_workspace(index, group)
    return ((group or current_super_workspace()) - 1) * #workspaces + index
end

local function get_current_workspace_index()
    local workspace = hl.get_active_workspace()
    if not workspace then return 1 end

    return ((workspace.id - 1) % 10) + 1
end

local function bind_workspace(key, index)
    hl.bind(mainMod .. " + " .. key, function()
        hl.dispatch(hl.dsp.focus({
            workspace = get_workspace(index)
        }))
    end)

    hl.bind(mainMod .. " + SHIFT + " .. key, function()
        hl.dispatch(hl.dsp.window.move({
            workspace = get_workspace(index)
        }))
    end)
end

for group = 1, superWorkspaceAmount do
    hl.bind(mainMod .. " + F" .. group, function()
        hl.dispatch(hl.dsp.focus({
            workspace = get_workspace(get_current_workspace_index(), group)
        }))
    end)
    hl.bind(mainMod .. " + SHIFT + F" .. group, function()
        hl.dispatch(hl.dsp.window.move({
            workspace = get_workspace(get_current_workspace_index(), group)
        }))
    end)
end

for index, keybinds in ipairs(workspaces) do
    local belgian_key, keypad_key, bound_monitor = table.unpack(keybinds)
    local key = index % 10

    -- Standard keyboard
    bind_workspace(key, index)

    -- Belgian keyboard layout
    bind_workspace(belgian_key, index)

    -- Numeric keypad
    bind_workspace(keypad_key, index)

    -- Monitor rule
    if bound_monitor then
        hl.workspace_rule({
            workspace = get_workspace(index, 1),
            monitor = bound_monitor
        })
    end
end

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})
