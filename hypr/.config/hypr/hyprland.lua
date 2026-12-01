-- MONITORS

-- icc = "/path/to/profile.icm" can be added per monitor for color accuracy
hl.monitor({
	output = "desc:ASUSTek COMPUTER INC VG279QM S5LMQS057297",
	mode = "1920x1080@239.76",
	position = "0x0",
	scale = 1,
})
hl.monitor({ output = "desc:Dell Inc. DELL P2719H 8D10MS2", mode = "1920x1080@60", position = "1920x0", scale = 1 })
hl.monitor({ output = "desc:BOE 0x0964", mode = "1920x1200@60", position = "3840x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 }) -- fallback for any other monitor

-- WORKSPACES

local asus = "ASUSTek COMPUTER INC VG279QM S5LMQS057297"
local oldDell = "Dell Inc. DELL P2719H 8D10MS2"
local newDell = "Dell Inc. DELL P2719H 8N9GPS2"
local laptop = "BOE 0x0964"

local function isConnected(desc)
	for _, m in ipairs(hl.get_monitors()) do
		if m.description == desc and not m.disabled then
			return true
		end
	end
	return false
end

-- Workspace rules are recomputed from scratch on every monitor change so a
-- previous layout can never leave stale rules behind.
local function applyWorkspaces()
	local map
	if isConnected(asus) or isConnected(oldDell) then
		map = { asus, asus, oldDell, oldDell, asus }
	elseif isConnected(newDell) then
		map = { newDell, newDell, newDell, newDell, newDell }
	else
		return -- laptop only: Hyprland puts everything on the remaining monitor
	end
	for i, desc in ipairs(map) do
		hl.workspace_rule({ workspace = tostring(i), monitor = "desc:" .. desc })
		if isConnected(desc) then
			hl.dispatch(hl.dsp.workspace.move({ workspace = i, monitor = "desc:" .. desc }))
		end
	end
	-- Laptop screen gets workspace 6 when docked with the new Dell
	if isConnected(newDell) and isConnected(laptop) then
		hl.workspace_rule({ workspace = "6", monitor = "desc:" .. laptop, default = true })
		hl.dispatch(hl.dsp.workspace.move({ workspace = 6, monitor = "desc:" .. laptop }))
	end
end

applyWorkspaces()
hl.on("monitor.added", applyWorkspaces)
hl.on("monitor.removed", applyWorkspaces)

-- LID SWITCH

local internal = "desc:BOE 0x0964"

local function log(msg)
	local f = io.open(os.getenv("HOME") .. "/.cache/hypr-lid.log", "a")
	if f then
		f:write(os.date("%H:%M:%S ") .. msg .. "\n")
		f:close()
	end
end

local function lidIsOpen()
	local f = io.open("/proc/acpi/button/lid/LID/state")
	if not f then
		return true
	end
	local s = f:read("*a")
	f:close()
	return s:find("open") ~= nil
end

-- true if any non-internal connector (HDMI/DP/...) is connected
local function externalConnected()
	local p = io.popen("grep -l '^connected' /sys/class/drm/card*-*/status 2>/dev/null")
	if not p then
		return false
	end
	local out = p:read("*a")
	p:close()
	for path in out:gmatch("[^\n]+") do
		if not path:find("eDP") then
			return true
		end
	end
	return false
end

local function enableInternal()
	hl.monitor({ output = internal, mode = "1920x1200@60", position = "3840x0", scale = 1, disabled = false })
end

-- Lid events can be missed (closed while docked, undocked during suspend), so
-- every lid/monitor event re-syncs the internal display with the real lid state.
local function syncInternal(reason)
	local open = lidIsOpen()
	log(reason .. ": lid " .. (open and "open" or "closed"))
	-- Never disable the only display: Hyprland would fall back to a virtual
	-- monitor and the panel stays black after the lid reopens.
	if open or not externalConnected() then
		enableInternal()
	else
		hl.monitor({ output = internal, disabled = true })
	end
end

hl.bind("switch:on:Lid Switch", function()
	syncInternal("lid close")
end, { locked = true })
hl.bind("switch:off:Lid Switch", function()
	syncInternal("lid open")
end, { locked = true })
hl.on("monitor.removed", function()
	syncInternal("monitor removed")
end)
hl.on("monitor.added", function()
	syncInternal("monitor added")
end)

syncInternal("config load")

-- PROGRAMS

local terminal = "kitty"
local fileManager = "thunar"
local menu = "rofi -show drun"
local mainMod = "SUPER"
local browser = "zen-browser"
local notesApp = "obsidian"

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
		gaps_in = 6,
		gaps_out = 16,
		border_size = 2,

		col = {
			active_border = { colors = { "rgba(8d97a8ff)", "rgba(a8b2beff)", "rgba(607080ff)" }, angle = 45 },
			inactive_border = "rgba(2a2e38cc)",
		},

		layout = "dwindle",
		resize_on_border = true, -- drag any edge to resize
	},
})

hl.config({
	decoration = {
		rounding = 12,

		active_opacity = 0.8,
		inactive_opacity = 0.62,
		fullscreen_opacity = 1.0, -- must be <= 1.0

		shadow = {
			enabled = true,
			range = 24,
			render_power = 4,
			color = "rgba(0f1014cc)",
			color_inactive = "rgba(0f101466)",
			offset = { 0, 4 },
		},

		blur = {
			enabled = true,
			size = 8,
			passes = 3,
			noise = 0.02,
			contrast = 0.88,
			brightness = 0.80,
			vibrancy = 0.18,
			vibrancy_darkness = 0.5,
			special = true, -- blur special workspace too
			popups = true, -- blur popups / tooltips
		},

		-- glow around active window — matches animated border colour
		glow = {
			enabled = true,
			range = 20,
			render_power = 3,
			color = "rgba(8d97a855)",
			color_inactive = "rgba(2a2e3844)",
		},
	},
})

hl.config({
	animations = {
		enabled = true,
		workspace_wraparound = true,
	},
})
hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("easeOutBack", { type = "bezier", points = { { 0.34, 1.56 }, { 0.64, 1 } } })
hl.curve("easeInOut", { type = "bezier", points = { { 0.85, 0 }, { 0.15, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

-- Windows
hl.animation({ leaf = "windowsIn", enabled = true, speed = 5, bezier = "easeOutBack", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "easeInOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "easeOutExpo" })

-- Borders
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "linear", style = "loop" }) -- animated gradient sweep

-- Fade
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "easeInOut" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 4, bezier = "easeInOut" })

-- Workspaces — satisfying slide with slight overshoot
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "easeOutBack", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "easeOutExpo", style = "slidevert" })

hl.config({
	dwindle = {
		preserve_split = true,
		smart_split = true,
		smart_resizing = true,
	},
})

hl.config({
	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		animate_manual_resizes = true,
		animate_mouse_windowdragging = true,
	},
})
hl.config({
	debug = {
		vfr = true,
	},
})

-- INPUT

hl.config({
	input = {
		kb_layout = "ch",
		follow_mouse = 1,
		sensitivity = -0.3,

		touchpad = {
			natural_scroll = true,
			tap_to_click = true,
			drag_lock = 1,
		},
	},
})

hl.config({
	gestures = {
		workspace_swipe_distance = 300, -- distance threshold
	},
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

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
hl.bind(mainMod .. " + M", hl.dsp.exit())

-- --- WINDOW STATE ---
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + V", hl.dsp.window.float())
hl.bind(mainMod .. " + SHIFT + F", function()
	hl.dispatch(hl.dsp.window.float())
	hl.dispatch(hl.dsp.window.center())
end)
hl.bind(mainMod .. " + CTRL + T", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + CTRL + R", hl.dsp.layout("rotatesplit")) -- rotate dwindle split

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
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -60, y = 0, relative = true }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 60, y = 0, relative = true }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = -60, relative = true }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = 60, relative = true }))

-- --- WORKSPACES ---
hl.bind(mainMod .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. " + 7", hl.dsp.focus({ workspace = 7 }))

hl.bind(mainMod .. " + SHIFT + 1", hl.dsp.window.move({ workspace = 1 }))
hl.bind(mainMod .. " + SHIFT + 2", hl.dsp.window.move({ workspace = 2 }))
hl.bind(mainMod .. " + SHIFT + 3", hl.dsp.window.move({ workspace = 3 }))
hl.bind(mainMod .. " + SHIFT + 4", hl.dsp.window.move({ workspace = 4 }))
hl.bind(mainMod .. " + SHIFT + 5", hl.dsp.window.move({ workspace = 5 }))

-- --- SCRATCHPAD ---
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- --- CLIPBOARD ---
hl.bind(
	mainMod .. " + SHIFT + V",
	hl.dsp.exec_cmd('cliphist list | rofi -dmenu -p "Clipboard" | cliphist decode | wl-copy')
)

-- --- SCREENSHOTS ---
hl.bind("Print", hl.dsp.exec_cmd("grimblast copysave active ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grimblast copysave area ~/Pictures/$(date +%Y-%m-%d_%H-%M-%S).png"))

-- --- DICTATING ---
hl.bind("SUPER + ALT + V", hl.dsp.exec_cmd("~/.local/bin/dictation-toggle"))

-- --- AUDIO ---
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute   @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)

-- --- BRIGHTNESS ---
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"))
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
	match = { class = "^(thunar)$" },
	float = true,
	size = { 960, 620 },
	center = true,
	opacity = "0.96 0.88",
	rounding = 14,
	animation = "slide",
})

-- Dolphin
hl.window_rule({
	match = { class = "^(dolphin)$" },
	float = true,
	size = { 1000, 660 },
	center = true,
	opacity = "0.96 0.88",
	rounding = 14,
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
	match = { title = "^(Picture-in-Picture)$" },
	float = true,
	pin = true,
	size = { 480, 270 },
	move = { "monitor_w-500", "monitor_h-290" },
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
