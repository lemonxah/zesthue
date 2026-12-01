-- Run Gamescope games on the 1440p center monitor.
hl.window_rule({
	match = { class = "gamescope" },
	monitor = "DP-3",
	immediate = true,
})

-- Dedicated app workspaces on DP-1. New windows open without switching focus.
-- The exact Steam class excludes games with classes such as steam_app_12345.
hl.window_rule({ name = "steam-workspace", match = { class = "(?i)^steam$" }, workspace = "9 silent" })
hl.window_rule({ name = "lutris-workspace", match = { class = "(?i)^(net\\.lutris\\.Lutris|lutris)$" }, workspace = "9 silent" })
hl.window_rule({ name = "discord-workspace", match = { class = "(?i)^discord$" }, workspace = "7 silent" })
hl.window_rule({ name = "slack-workspace", match = { class = "(?i)^slack$" }, workspace = "8 silent" })
hl.window_rule({ name = "spotify-workspace", match = { class = "(?i)^spotify$" }, workspace = "8 silent" })

