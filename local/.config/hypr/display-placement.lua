-- Hyprland 0.57 gives XWayland a separate monitor coordinate layout.
-- Set the X11 default output, and recover ordinary floating X11 windows
-- that land wholly outside every screen. This is a placement workaround;
-- it does not change XWayland's layout or force games to a resolution.

local function set_primary()
	local monitor = hl.get_monitor("DP-3")
	if monitor and monitor.enabled then
		hl.exec_cmd("xrandr --output DP-3 --primary")
	end
end

local function recover_window(window)
	if not window or not window.mapped or not window.xwayland or not window.floating
		or window.hidden or not window.accepts_input or window.pinned
		or (window.fullscreen or 0) ~= 0 then
		return
	end
	local workspace = window.workspace
	if not workspace or workspace.special then
		return
	end
	local position, size = window.at, window.size
	-- Ignore tiny helper surfaces; only recover usable desktop windows.
	if not position or not size or size.x < 64 or size.y < 64 then
		return
	end
	for _, monitor in ipairs(hl.get_monitors()) do
		-- mode.width/height are Hyprland's logical (scaled/rotated) dimensions.
		local mode = monitor.mode
		if monitor.enabled and position.x < monitor.x + mode.width
			and position.x + size.x > monitor.x
			and position.y < monitor.y + mode.height
			and position.y + size.y > monitor.y then
			return -- Even partly visible windows retain their chosen position.
		end
	end
	local monitor = workspace.monitor
	if not monitor or not monitor.enabled then
		return
	end
	local mode = monitor.mode
	hl.dispatch(hl.dsp.window.move({
		window = window,
		x = monitor.x + math.max(0, math.floor((mode.width - size.x) / 2)),
		y = monitor.y + math.max(0, math.floor((mode.height - size.y) / 2)),
		relative = false,
	}))
end

local pending = {}
local function check_window(window)
	if not window or not window.mapped or not window.xwayland then
		return
	end
	local id = window.stable_id
	if pending[id] then
		return
	end
	pending[id] = true
	-- Wine can request its saved geometry after the initial map event.
	-- Bounded checks avoid a polling daemon or fighting later manual moves.
	for _, delay in ipairs({ 250, 1500, 5000 }) do
		hl.timer(function()
			recover_window(window)
			if delay == 5000 then
				pending[id] = nil
			end
		end, { timeout = delay, type = "oneshot" })
	end
end

hl.on("window.open", check_window)
hl.on("window.active", check_window)
hl.on("hyprland.start", set_primary)
hl.on("monitor.layout_changed", set_primary)
hl.on("config.reloaded", function()
	set_primary()
	for _, window in ipairs(hl.get_windows()) do
		check_window(window)
	end
end)
