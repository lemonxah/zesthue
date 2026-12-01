---@diagnostic disable: undefined-global

-- ============================================
-- Monitor Configuration
-- 1080p@60 + 1440p@120 HDR (10-bit) + 1080p@60
-- ============================================

-- === LEFT MONITOR (1080p) ===
hl.monitor({
	output = "DP-2", -- ← Change this to your actual monitor name
	mode = "1920x1080@60",
	position = "0x0",
	scale = 1.0,
})

-- === CENTER MONITOR (1440p@120Hz HDR) - Main ===
hl.monitor({
	output = "DP-3", -- ← Change this to your actual monitor name
	mode = "2560x1440@120",
	position = "1920x0", -- Right of the left 1080p
	scale = 1.0,
	-- DP 1.2 bandwidth: use 120 Hz for a 10-bit RGB signal.
	bitdepth = 10,
	cm = "hdr", -- Keep the center display in HDR, including the desktop.
	-- Keep SDR desktop white below this display's ~302-nit HDR peak.
	sdr_max_luminance = 300,
	sdrsaturation = 1.45, -- Vibrancy boost for SDR desktop apps in HDR.
})

-- === RIGHT MONITOR (1080p) ===
hl.monitor({
	output = "DP-1", -- ← Change this to your actual monitor name
	mode = "1920x1080@60",
	position = "4480x0", -- 1920 + 2560 = 4480
	scale = 1.0,
})
