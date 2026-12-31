-- MONITORS

-- Static monitor rules live in dms/outputs.lua (editable from DMS Settings -> Displays).
-- The dynamic workspace + lid logic below stays here.
require("dms.outputs")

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

-- AUTOSTART

-- DMS is started by systemd (dms.service, wanted by hyprland-session.target),
-- NOT from here. It replaces waybar, dunst, hyprpaper, hyprpolkitagent and cliphist.
hl.on("hyprland.start", function()
	hl.exec_cmd("hypridle") -- kept; its lock_cmd calls the DMS lock screen
	hl.exec_cmd("nm-applet --indicator")
end)

-- LOOK & FEEL

-- DMS theme fragments load first; everything set below overrides them.
require("dms.colors")
require("dms.layout")
require("dms.cursor")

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

-- Animations: see animations.lua (speed synced to DMS Settings)
require("animations")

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

-- DMS regenerates dms/input.lua (touchpad only) and drops anything else,
-- so my input settings live here, after it, and always win.
-- The 3-finger workspace swipe gesture comes from dms/binds.lua.
require("dms.input")
hl.config({
	input = {
		kb_layout = "ch",
		kb_variant = "de", -- Swiss German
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

-- KEYBINDS
--
-- dms/binds.lua      DMS stock binds (DMS-owned, refreshed by `dms setup`)
-- dms/binds-user.lua my overrides + extra binds; edit via DMS Settings -> Keybinds
--                    or `dms keybinds set hyprland "<key>" "<action>" --desc "..."`
-- Only binds that need a Lua function stay here (the DMS editor can't hold them).
-- Note: in this Hyprland build a second hl.bind on a key ADDS a bind, so unbind first.
require("dms.binds")
require("dms.binds-user")

-- Float + center in one press (plain float toggle is Super+Shift+T)
pcall(hl.unbind, "SUPER + SHIFT + V")
hl.bind("SUPER + SHIFT + V", function()
	hl.dispatch(hl.dsp.window.float())
	hl.dispatch(hl.dsp.window.center())
end, { description = "Float + center window" })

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

-- DMS window-rules editor (Super+Shift+W)
require("dms.windowrules")

hl.env("LANG", "en_GB.UTF-8")
hl.env("LC_ALL", "en_GB.UTF-8")
hl.env("XDG_DATA_DIRS", "/usr/local/share:/usr/share:/usr/share/applications:" .. os.getenv("HOME") .. "/.local/share")

hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
})
