-- Per-output monitor rules (copied from hyprland.lua on 2026-12-01).
-- DMS Settings -> Displays rewrites this file.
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
