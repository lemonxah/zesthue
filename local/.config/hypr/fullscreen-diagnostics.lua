-- Temporary fullscreen-state diagnostics. Automatic capture stops after five
-- minutes; Super+Ctrl+F12 can capture the state while a workspace looks empty.
-- Records window classes and geometry, never titles or application contents.
local path = os.getenv("HOME") .. "/.local/state/hypr-fullscreen-debug.log"
local deadline = os.time() + 300
local queued = false

local function value(v)
	return tostring(v):gsub("[\r\n\t]", " ")
end

local function capture()
	local file = io.open(path, "a+")
	if not file then
		return
	end
	if (file:seek("end") or 0) > 262144 then
		file:close()
		file = io.open(path, "w")
		if not file then
			return
		end
	end
	file:write("\nSNAPSHOT ", os.date("%Y-%m-%d %H:%M:%S"), "\n")
	for _, monitor in ipairs(hl.get_monitors()) do
		local ws = monitor.active_workspace
		file:write("MONITOR ", value(monitor.name), " workspace=", value(ws and ws.name),
			" focused=", value(monitor.focused), "\n")
	end
	for _, ws in ipairs(hl.get_workspaces()) do
		local full = ws.fullscreen_window
		file:write("WORKSPACE ", value(ws.name), " visible=", value(ws.visible),
			" fullscreen=", value(ws.has_fullscreen), " mode=", value(ws.fullscreen_mode),
			" owner=", value(full and full.stable_id), " windows=", value(ws.windows), "\n")
	end
	for _, window in ipairs(hl.get_windows()) do
		local ws, pos, size = window.workspace, window.at or {}, window.size or {}
		file:write("WINDOW ", value(window.stable_id), " class=", value(window.class),
			" workspace=", value(ws and ws.name), " mapped=", value(window.mapped),
			" hidden=", value(window.hidden), " visible=", value(window.visible),
			" input=", value(window.accepts_input), " active=", value(window.active),
			" fullscreen=", value(window.fullscreen), " client=", value(window.fullscreen_client),
			" handler=", value(window.fullscreen_handler), " at=", value(pos.x), ",", value(pos.y),
			" size=", value(size.x), ",", value(size.y), "\n")
	end
	file:close()
end

local function schedule()
	-- --verify-config has no live outputs or event loop to schedule timers on.
	if os.time() > deadline or queued or #hl.get_monitors() == 0 then
		return
	end
	queued = true
	hl.timer(function()
		queued = false
		capture()
	end, { timeout = 600, type = "oneshot" })
end

for _, event in ipairs({ "config.reloaded", "window.fullscreen", "window.open",
	"window.close", "window.move_to_workspace", "workspace.active" }) do
	hl.on(event, schedule)
end
hl.bind("SUPER + CTRL + F12", capture, { description = "Capture fullscreen workspace state" })
