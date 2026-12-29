-- Hyprland 0.57+ configuration
-- Based on the previous Sway setup.
-- Reloads automatically when this file is saved.

----------------
-- APPLICATIONS
----------------

local terminal = "alacritty"
--local launcher = "hyprlauncher"
local launcher = "noctalia msg panel-toggle launcher"

-- CapsLock is remapped to Hyper below, so MOD3 is the main modifier.
local mod = "MOD3"
local super = mod .. " + SHIFT"

----------------
-- MONITORS
----------------

-- The internal panel. Leave mode selection to the monitor's preferred mode.
hl.monitor({
    output = "eDP-1",
    mode = "preferred",
    position = "auto",
    scale = 1,
})

----------------
-- ENVIRONMENT
----------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

----------------
-- INPUT
----------------

hl.config({
    input = {
        kb_layout = "us",
        kb_options = "caps:hyper",

        -- Match Sway's focus_follows_mouse no.
        follow_mouse = 0,

        touchpad = {
            natural_scroll = false,
        },
    },

    cursor = {
        -- Hide the cursor after ten seconds of inactivity, or while typing.
        inactive_timeout = 10,
        hide_on_key_press = true,
    },
})

-- TrackPoint
hl.device({
    name = "2:10:TPPS/2_IBM_TrackPoint",
    accel_profile = "adaptive",
    sensitivity = -0.2,
})

-- External mouse
hl.device({
    name = "9639:64097:Compx_2.4G_Receiver_Mouse",
    accel_profile = "adaptive",
    sensitivity = 0.2,
})

----------------
-- APPEARANCE
----------------

hl.animation({
    leaf = "global",
    enabled = true,
    speed = 1,
    bezier = "default",
})

-- Smart gaps: remove gaps when a workspace has exactly one tiled window.
hl.workspace_rule({
    workspace = "w[tv1]",
    gaps_in = 0,
    gaps_out = 0,
})
-- And also disable rounding
hl.window_rule({
    match = {
        float = false,
        workspace = "w[tv1]s[false]",
    },
    border_size = 0,
    rounding = 0,
})

hl.config({
    general = {
        gaps_in = 10,
        gaps_out = 4,
        border_size = 3,

        -- Gruvbox Dark Hard-inspired borders.
        col = {
            active_border = "#d79921",
            inactive_border = "#504945",
        },

        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",

		no_focus_fallback = true,
    },

    decoration = {
        rounding = 5,
        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = false,
        },

        blur = {
            enabled = false,
        },
    },

    dwindle = {
        preserve_split = true,
        smart_split = false,
        smart_resizing = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },

    -- Disable focus-follows-mouse behaviour explicitly.
    binds = {
        allow_workspace_cycles = true,
    },
})

----------------
-- WORKSPACES
----------------

local workspaces = {
    [1]  = "internet",
    [2]  = "internet",
    [3]  = "terminal",
    [4]  = "terminal",
    [5]  = "messages",
    [6]  = "anything",
    [7]  = "watching",
    [8]  = "watching",
    [9]  = "bglisten",
    [10] = "fullmax",
}

for id, name in pairs(workspaces) do
    hl.workspace_rule({
        workspace = tostring(id),
        default_name = id .. ":" .. name,
        persistent = true,
    })
end

----------------
-- AUTOSTART
----------------

hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
    hl.exec_cmd("gammastep")

    -- Keep a terminal available in the scratch special workspace.
    -- It is restarted if its window is closed.
    hl.exec_cmd("sh -c 'while true; do alacritty --class scratch,scratch; done'")
end)

----------------
-- KEYBINDINGS
----------------

-- Applications
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd("firefox"))
hl.bind(super .. " + P", hl.dsp.exec_cmd("mediaplay"))
hl.bind(super .. " + C", hl.dsp.exec_cmd("configure"))

-- Close and reload
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + R", hl.dsp.reload_config())

-- Focus and move windows (Vim-style directions)
for key, direction in pairs({
    H = "l",
    J = "d",
    K = "u",
    L = "r",
}) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(super .. " + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- Workspaces: MOD3 + number; MOD3 + SHIFT + number moves the window.
for i = 1, 10 do
    local key = tostring(i % 10)
    local workspace = tostring(i)

    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(super .. " + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

-- Scratchpad
hl.bind(mod .. " + GRAVE", hl.dsp.workspace.toggle_special("scratch"))
hl.bind(super .. " + GRAVE", hl.dsp.window.move({ workspace = "special:scratch" }))

-- Layout and window state
hl.bind(mod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mod .. " + SHIFT + SPACE", hl.dsp.window.float())
hl.bind(mod .. " + E", hl.dsp.layout("togglesplit"))

-- Hyprland groups provide tabbed groups of windows.
hl.bind(mod .. " + W", hl.dsp.group.toggle())
hl.bind(mod .. " + S", hl.dsp.group.next())

-- Move a window to the full-screen workspace.
hl.bind(super .. " + F", hl.dsp.window.move({ workspace = workspaces[10] }))

-- Switch focus between tiled and floating windows.
hl.bind(mod .. " + SPACE", function()
    local window = hl.get_active_window()
    if not window then
        return
    end

    hl.dispatch(hl.dsp.window.cycle_next({
        floating = not window.floating,
        tiled = window.floating,
    }))
end)

-- Mouse-driven move and resize.
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

----------------
-- RESIZE
----------------

-- Direct resize bindings. Each press changes the relevant dimension by 10px.
hl.bind(mod .. " + ALT + H", hl.dsp.window.resize({ x = -10, y = 0, relative = true }))
hl.bind(mod .. " + ALT + J", hl.dsp.window.resize({ x = 0, y = 10, relative = true }))
hl.bind(mod .. " + ALT + K", hl.dsp.window.resize({ x = 0, y = -10, relative = true }))
hl.bind(mod .. " + ALT + L", hl.dsp.window.resize({ x = 10, y = 0, relative = true }))

----------------
-- MEDIA / HARDWARE KEYS
----------------

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), {
    locked = true,
    repeating = true,
})
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), {
    locked = true,
    repeating = true,
})

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 5"), {
    locked = true,
    repeating = true,
})
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 5"), {
    locked = true,
    repeating = true,
})
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pamixer -t"), { locked = true })
hl.bind("SHIFT + XF86AudioMute", hl.dsp.exec_cmd("pavucontrol"), { locked = true })

hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })

-- The previous Sway config also used the arrow keys for media control.
hl.bind(mod .. " + LEFT", hl.dsp.exec_cmd("playerctl previous"))
hl.bind(mod .. " + RIGHT", hl.dsp.exec_cmd("playerctl next"))
hl.bind(mod .. " + UP", hl.dsp.exec_cmd("playerctl stop"))
hl.bind(mod .. " + DOWN", hl.dsp.exec_cmd("playerctl play-pause"))

----------------
-- SCREENSHOTS
----------------

hl.bind("PRINT", hl.dsp.exec_cmd("grimshot copy area"))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("grimshot --notify save screen ~/screenshot.png"))

----------------
-- WINDOW RULES
----------------

-- Floating utility windows.
hl.window_rule({
    name = "float-pavucontrol",
    match = { class = "pavucontrol" },
    float = true,
})

hl.window_rule({
    name = "float-zoom",
    match = { class = "zoom" },
    float = true,
})

hl.window_rule({
    name = "float-floating-instance",
    match = { class = "^floating$" },
    float = true,
})

hl.window_rule({
    name = "float-r-x11",
    match = { class = "^R_x11$" },
    float = true,
})

-- Remote desktop windows go to the watching workspace and start fullscreen.
hl.window_rule({
    name = "wlfreerdp-workspace",
    match = { class = "wlfreerdp" },
    workspace = workspaces[8],
    fullscreen = true,
})

-- The persistent scratch terminal belongs to the special workspace.
hl.window_rule({
    match = {
        initial_class = "scratch",
    },
    float = true,
    center = true,
    size = { 1000, 700 },
    workspace = "special:scratch silent",
})

hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 1,
    bezier = "default",
    style = "slidefadevert -50%",
})

-- For Noctalia Color templates
require("noctalia").apply_theme()
