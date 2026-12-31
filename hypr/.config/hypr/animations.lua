-- Hyprland window/workspace animations, synced to DMS Settings.
--
-- DMS "animation duration" scales every speed below. At the DMS default (500 ms)
-- the speeds are exactly as written. Higher duration means slower. Setting it to 0,
-- or turning on "reduce motion", disables Hyprland animations too.
-- The curves and styles below are not in DMS and stay hand-tuned here.
--
-- ~/.config/hypr/scripts/dms-anim-sync.sh (systemd: hypr-dms-anim-sync.path)
-- reloads Hyprland when those DMS values change.
-- Hyprland speed = duration in deciseconds (higher = slower).

local REFERENCE_MS = 500 -- DMS default animationDuration

local function dmsAnimation()
	local f = io.open(os.getenv("HOME") .. "/.config/dms/settings.json")
	if not f then
		return REFERENCE_MS, false
	end
	local s = f:read("*a")
	f:close()
	local duration = tonumber(s:match('"animationDuration"%s*:%s*(%d+)')) or REFERENCE_MS
	local reduce = s:match('"reduceMotion"%s*:%s*true') ~= nil
	return duration, reduce
end

local duration, reduceMotion = dmsAnimation()
local enabled = duration > 0 and not reduceMotion
local scale = duration / REFERENCE_MS

local function speed(base)
	return math.max(0.1, math.floor(base * scale * 100 + 0.5) / 100)
end

hl.config({
	animations = {
		enabled = enabled,
		workspace_wraparound = true,
	},
})

hl.curve("easeOutExpo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("easeOutBack", { type = "bezier", points = { { 0.34, 1.56 }, { 0.64, 1 } } })
hl.curve("easeInOut", { type = "bezier", points = { { 0.85, 0 }, { 0.15, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

-- Windows
hl.animation({ leaf = "windowsIn", enabled = true, speed = speed(5), bezier = "easeOutBack", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = speed(4), bezier = "easeInOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = speed(4), bezier = "easeOutExpo" })

-- Borders (the gradient sweep is decorative and not scaled)
hl.animation({ leaf = "border", enabled = true, speed = speed(8), bezier = "linear" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 100, bezier = "linear", style = "loop" })

-- Fade
hl.animation({ leaf = "fade", enabled = true, speed = speed(4), bezier = "easeInOut" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = speed(4), bezier = "easeInOut" })

-- Workspaces: slide with slight overshoot
hl.animation({ leaf = "workspaces", enabled = true, speed = speed(5), bezier = "easeOutBack", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = speed(5), bezier = "easeOutExpo", style = "slidevert" })
