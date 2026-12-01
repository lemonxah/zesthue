local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local ok, palette = pcall(dofile, config_home .. "/hypr/palette.lua")
if not ok or type(palette) ~= "table" then
    palette = dofile(config_home .. "/zesthue/defaults/palette.lua")
end
local state_home = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
local follow_mouse = 1
local focus_state = io.open(state_home .. "/zesthue/focus-mode", "r")
if focus_state then
    if focus_state:read("l") == "click" then
        follow_mouse = 2
    end
    focus_state:close()
end
local function rgba(name, alpha)
    return "rgba(" .. palette[name] .. alpha .. ")"
end

hl.config({
    general = {
        layout = "dwindle",
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        -- Drag window borders/gaps to resize, with a directional resize cursor.
        resize_on_border = true,
        hover_icon_on_border = true,
        col = {
            active_border = { colors = { rgba("cyan", "ff"), rgba("indigo", "ff"), rgba("pink", "ff") }, angle = 45 },
            inactive_border = rgba("trough", "cc"),
        },
    },
    -- Keep the orientation selected with Super + J instead of recalculating it.
    dwindle = { preserve_split = true },
    decoration = {
        rounding = 10,
        rounding_power = 2,
        shadow = { enabled = true, range = 18, render_power = 3, color = rgba("shadow", "bb") },
        glow = { enabled = true, range = 7, render_power = 3, color = rgba("cyan", "22"), color_inactive = "rgba(00000000)" },
        blur = { enabled = true, size = 5, passes = 2, vibrancy = 0.12 },
    },
    animations = { enabled = true },
    input = { follow_mouse = follow_mouse },
})

hl.curve("zestOut", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 3.5, bezier = "zestOut" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 3, bezier = "zestOut", style = "popin 96%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "zestOut", style = "popin 96%" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "zestOut" })
hl.animation({ leaf = "fade", enabled = true, speed = 2.5, bezier = "zestOut" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "zestOut", style = "slide" })

hl.layer_rule({ name = "zesthue-bar-blur", match = { namespace = "waybar" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "zesthue-launcher-blur", match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "zesthue-notification-blur", match = { namespace = "swaync-.*" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "zesthue-screenshot-freeze", match = { namespace = "hyprpicker" }, no_anim = true })
hl.layer_rule({ name = "zesthue-screenshot-selection", match = { namespace = "selection" }, no_anim = true })
