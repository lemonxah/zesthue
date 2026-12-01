local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local ok, c = pcall(dofile, config_home .. "/swayimg/colors.lua")
if not ok then
	c = dofile(config_home .. "/zesthue/defaults/swayimg-colors.lua")
end

swayimg.decoration = false

swayimg.imagelist.adjacent = true
swayimg.imagelist.order = "numeric"

swayimg.viewer.on_key("left", function()
	swayimg.viewer.open("prev")
end)
swayimg.viewer.on_key("right", function()
	swayimg.viewer.open("next")
end)

swayimg.text.font = "JetBrainsMono Nerd Font"
swayimg.text.size = 16
swayimg.text.color = c.text
swayimg.text.background = c.text_background
swayimg.text.shadow = c.shadow

swayimg.viewer.set_window_background(c.window)
swayimg.viewer.set_image_chessboard(16, c.chess_light, c.chess_dark)
swayimg.viewer.mark_color = c.accent

swayimg.slideshow.set_window_background(c.window)
swayimg.slideshow.set_image_chessboard(16, c.chess_light, c.chess_dark)
swayimg.slideshow.mark_color = c.accent

swayimg.gallery.window_color = c.window
swayimg.gallery.unselected_color = c.tile
swayimg.gallery.selected_color = c.tile_selected
swayimg.gallery.border_color = c.accent
swayimg.gallery.border_size = 3
swayimg.gallery.mark_color = c.accent
