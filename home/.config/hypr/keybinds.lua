-- ============================================
-- Variables
-- ============================================
local mainMod = "SUPER"
local terminal = "kitty"
local browser = "firefox"
local fileManager = "thunar"
local dmenu = "rofi -show drun"
local rmenu = "rofi -show run"

-- ============================================
-- Keybindings
-- ============================================
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(
	mainMod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
-- Leave Super+C / Super+V available for Kitty's clipboard shortcuts.
hl.bind(mainMod .. " + X", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating window" })
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(dmenu))
hl.bind(mainMod .. " + CTRL + SPACE", hl.dsp.exec_cmd(rmenu))

-- Headphone and keyboard media buttons, including while the screen is locked.
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, ignore_mods = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, ignore_mods = true })

-- Screenshots: copy to clipboard; add Ctrl to also save, Shift for all monitors.
hl.bind(
	"Print",
	hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/screenshot.sh region clipboard"),
	{ description = "Copy selected area screenshot" }
)
hl.bind(
	"SHIFT + Print",
	hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/screenshot.sh all clipboard"),
	{ description = "Copy all monitors screenshot" }
)
hl.bind(
	"CTRL + Print",
	hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/screenshot.sh region save"),
	{ description = "Save and copy selected area screenshot" }
)
hl.bind(
	"CTRL + SHIFT + Print",
	hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/screenshot.sh all save"),
	{ description = "Save and copy all monitors screenshot" }
)

-- Move window with Super + Left Mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Resize window with Super + Right Mouse
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
-- Toggle Fullscreen
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
-- ============================================
-- Window Switching (Global - across all monitors)
-- ============================================

-- Alt + Tab: Cycle through all visible windows on all monitors
hl.bind("ALT + Tab", hl.dsp.window.cycle_next({ visible = true }))
hl.bind("ALT + Tab", hl.dsp.window.alter_zorder({ mode = "top" }))

-- SUPER + Tab: Jump to the last focused window (global)
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ last = true }))

-- Super + arrows: focus the neighboring window in that direction.
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }), { description = "Focus window to the left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus window to the right" })
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }), { description = "Focus window above" })
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }), { description = "Focus window below" })

-- Super + J: change the focused tiled split between side-by-side and stacked.
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"), { description = "Toggle horizontal/vertical split" })

-- Super + Shift + arrows: move the focused window in that direction.
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.move({ direction = "down" }))

-- Workspace bindings
-- Loop to create bindings for 1-9
for i = 1, 9 do
	local workspace = tostring(i)

	-- Switch to workspace (SUPER + 1-9)
	hl.bind(mainMod .. " + " .. workspace, hl.dsp.focus({ workspace = i }))

	-- Move active window to workspace (SUPER + SHIFT + 1-9)
	hl.bind(mainMod .. " + SHIFT + " .. workspace, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("zbctl toggle"), { description = "Toggle ZestBay UI" })

hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd("~/.local/bin/zesthue pick"), { description = "Pick wallpaper" })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("~/.local/bin/zesthue random"), { description = "Random wallpaper" })

-- Media controlls
hl.bind(
	mainMod .. " + F12",
	hl.dsp.global("zestbay:master-volume-up"),
	{ repeating = true, locked = true, description = "Master volume up" }
)
hl.bind(
	mainMod .. " + F11",
	hl.dsp.global("zestbay:master-volume-down"),
	{ repeating = true, locked = true, description = "Master volume down" }
)
hl.bind(
	mainMod .. " + F10",
	hl.dsp.global("zestbay:master-volume-mute"),
	{ locked = true, description = "Mute master volume" }
)
