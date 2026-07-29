--------------------------------------------------------------------------------
-- HYPRLAND CONFIG — enhanced eye candy edition (Lua, Hyprland 0.55+)
-- Translated from hyprland.conf (hyprlang). See https://wiki.hypr.land/Configuring/Start/
--------------------------------------------------------------------------------

-- MONITORS

-- icc = "/path/to/profile.icm" can be added per monitor for color accuracy
hl.monitor({ output = "desc:ASUSTek COMPUTER INC VG279QM S5LMQS057297", mode = "1920x1080@239.76", position = "0x0", scale = 1 })
hl.monitor({ output = "desc:Dell Inc. DELL P2719H 8D10MS2", mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "desc:AU Optronics 0x403D", mode = "1920x1080@60", position = "3840x0", scale = 1.25 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 }) -- fallback for any other monitor

-- WORKSPACES

hl.workspace_rule({ workspace = "1", monitor = "desc:ASUSTek COMPUTER INC VG279QM S5LMQS057297" })
hl.workspace_rule({ workspace = "2", monitor = "desc:ASUSTek COMPUTER INC VG279QM S5LMQS057297" })
hl.workspace_rule({ workspace = "3", monitor = "desc:Dell Inc. DELL P2719H 8D10MS2" })
hl.workspace_rule({ workspace = "4", monitor = "desc:Dell Inc. DELL P2719H 8D10MS2" })
hl.workspace_rule({ workspace = "5", monitor = "desc:ASUSTek COMPUTER INC VG279QM S5LMQS057297" })

-- LID SWITCH

-- The old "hyprctl keyword monitor ..." trick for dynamically disabling a monitor
-- has no direct equivalent now that keywords are gone — call hl.monitor() from a
-- plain lua function instead. `locked` keeps it working over the lockscreen.
hl.bind("switch:on:Lid Switch", function()
    hl.monitor({ output = "desc:AU Optronics 0x403D", disabled = true })
end, { locked = true })

hl.bind("switch:off:Lid Switch", function()
    hl.monitor({ output = "desc:AU Optronics 0x403D", mode = "1920x1080@60", position = "3840x0", scale = 1.5 })
end, { locked = true })

-- PROGRAMS

local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "rofi -show drun"
local mainMod      = "SUPER"
local browser      = "zen-browser"
local notesApp     = "obsidian"

-- AUTOSTART

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("dunst")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-- LOOK & FEEL

hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 16,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(8d97a8ff)", "rgba(a8b2beff)", "rgba(607080ff)" }, angle = 45 },
            inactive_border = "rgba(2a2e38cc)",
        },

        layout           = "dwindle",
        resize_on_border = true, -- drag any edge to resize
    },
})

hl.config({
    decoration = {
        rounding = 12,

        active_opacity     = 0.8,
        inactive_opacity   = 0.62,
        fullscreen_opacity = 1.0, -- must be <= 1.0

        shadow = {
            enabled        = true,
            range          = 24,
            render_power   = 4,
            color          = "rgba(0f1014cc)",
            color_inactive = "rgba(0f101466)",
            offset         = { 0, 4 },
        },

        blur = {
            enabled           = true,
            size              = 8,
            passes            = 3,
            noise             = 0.02,
            contrast          = 0.88,
            brightness        = 0.80,
            vibrancy          = 0.18,
            vibrancy_darkness = 0.5,
            special           = true, -- blur special workspace too
            popups            = true, -- blur popups / tooltips
        },

        -- glow around active window — matches animated border colour
        glow = {
            enabled        = true,
            range          = 20,
            render_power   = 3,
            color          = "rgba(8d97a855)",
            color_inactive = "rgba(2a2e3844)",
        },
    },
})

-- Smooth, springy animations
hl.config({
    animations = {
        enabled              = true,
        workspace_wraparound = true, -- first/last workspace animate as adjacent
    },
})

hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 },    { 0.3, 1 } } })
hl.curve("easeOutBack", { type = "bezier", points = { { 0.34, 1.56 }, { 0.64, 1 } } })
hl.curve("easeInOut",   { type = "bezier", points = { { 0.85, 0 },    { 0.15, 1 } } })
hl.curve("linear",      { type = "bezier", points = { { 0, 0 },       { 1, 1 } } })

-- Windows
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 5, bezier = "easeOutBack", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "easeInOut",   style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "easeOutExpo" })

-- Borders
hl.animation({ leaf = "border",      enabled = true, speed = 8,   bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "linear", style = "loop" }) -- animated gradient sweep

-- Fade
hl.animation({ leaf = "fade",    enabled = true, speed = 4, bezier = "easeInOut" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 4, bezier = "easeInOut" })

-- Workspaces — satisfying slide with slight overshoot
hl.animation({ leaf = "workspaces",      enabled = true, speed = 5, bezier = "easeOutBack", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "easeOutExpo", style = "slidevert" })

hl.config({
    dwindle = {
        preserve_split = true,
        smart_split    = true, -- auto-picks split direction
        smart_resizing = true,
    },
})

hl.config({
    misc = {
        force_default_wallpaper     = 0,
        disable_hyprland_logo       = true,
        animate_manual_resizes      = true,
        animate_mouse_windowdragging = true,
    },
})

-- moved here from misc in 0.55; keeps variable frame rate for power saving
hl.config({
    debug = {
        vfr = true,
    },
})

-- INPUT

hl.config({
    input = {
        kb_layout    = "ch",
        follow_mouse = 1,

        touchpad = {
            natural_scroll = true,
            tap_to_click   = true, -- renamed from tap-to-click
            drag_lock      = 1,    -- was a bool; now int: 0 off / 1 timeout / 2 sticky
        },
    },
})

hl.config({
    gestures = {
        workspace_swipe_distance = 300, -- distance threshold
    },
})

-- 3-finger horizontal swipe -> switch workspace
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
-- pinch zoom — live cursor magnification (enabled by default, no toggle needed)
-- use 2-finger pinch on trackpad

-- KEYBINDS

-- APPS
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd(notesApp)) -- was `$obsidian`, an undefined variable in the old config
hl.bind("ALT + SPACE", hl.dsp.exec_cmd(menu))

-- --- SYSTEM ---
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd("hyprlock"))
-- the wiki strongly recommends against binding `exit` directly; prefer hyprshutdown if present
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch exit"))

-- --- WINDOW STATE ---
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + V", hl.dsp.window.float())
hl.bind(mainMod .. " + SHIFT + F", function()
    hl.dispatch(hl.dsp.window.float())
    hl.dispatch(hl.dsp.window.center())
end)
hl.bind(mainMod .. " + CTRL + T", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + CTRL + R", hl.dsp.layout("rotatesplit")) -- rotate dwindle split
-- group management: was an invalid old-style param (`movewindow, move_into_or_create_group`); toggling
-- the active window into/out of a group is the closest direct equivalent.
hl.bind(mainMod .. " + G", hl.dsp.group.toggle())

-- --- FOCUS ---
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "d" }))

-- --- MOVE WINDOWS ---
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "d" }))

-- --- RESIZE ---
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -60, y = 0,   relative = true }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 60,  y = 0,   relative = true }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0,   y = -60, relative = true }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0,   y = 60,  relative = true }))

-- --- WORKSPACES ---
hl.bind(mainMod .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + 5", hl.dsp.focus({ workspace = 5 }))

hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))

-- --- SCRATCHPAD ---
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- --- CLIPBOARD ---
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd('cliphist list | rofi -dmenu -p "Clipboard" | cliphist decode | wl-copy'))

-- --- SCREENSHOTS ---
hl.bind("Print", hl.dsp.exec_cmd('grimblast copysave active ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('grimblast copysave area ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png'))

-- --- DICTATING ---
hl.bind("SUPER + ALT + V", hl.dsp.exec_cmd("~/.local/bin/dictation-toggle"))

-- --- AUDIO ---
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute   @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })

-- --- BRIGHTNESS ---
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"))

-- WINDOW RULES

-- Rofi — no animation, no blur overhead
hl.window_rule({ match = { class = "^(rofi)$" }, no_anim = true })

-- System floats
hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true, size = { 700, 400 }, center = true })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true, center = true })
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true, center = true })

-- Thunar
hl.window_rule({
    match     = { class = "^(thunar)$" },
    float     = true,
    size      = { 960, 620 },
    center    = true,
    opacity   = "0.96 0.88",
    rounding  = 14,
    animation = "slide",
})

-- Dolphin
hl.window_rule({
    match     = { class = "^(dolphin)$" },
    float     = true,
    size      = { 1000, 660 },
    center    = true,
    opacity   = "0.96 0.88",
    rounding  = 14,
    animation = "slide",
})

-- Terminal
hl.window_rule({ match = { class = "^(kitty)$" }, opacity = "0.800 0.700" })

-- Firefox
hl.window_rule({ match = { class = "^(firefox)$" }, opacity = "0.98 0.90" })
-- Obsidian
hl.window_rule({ match = { class = "^(obsidian)$" }, opacity = "1.0 0.93" })

-- Picture-in-Picture — always on top, pinned
hl.window_rule({
    match  = { title = "^(Picture-in-Picture)$" },
    float  = true,
    pin    = true,
    size   = { 480, 270 },
    move   = { "monitor_w-500", "monitor_h-290" },
})

-- Notifications (dunst) — no shadow, no blur
hl.window_rule({ match = { class = "^(dunst)$" }, no_shadow = true, no_blur = true })

hl.env("LANG", "en_GB.UTF-8")
hl.env("LC_ALL", "en_GB.UTF-8")
hl.env("XDG_DATA_DIRS", "/usr/local/share:/usr/share:/usr/share/applications:" .. os.getenv("HOME") .. "/.local/share")

hl.config({
    xwayland = {
        force_zero_scaling = true,
    },
})
