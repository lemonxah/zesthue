-- NVIDIA Environment Variables
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")

-- Disable hardware cursors (fix for disappearing/flickering cursors)
hl.config({
	cursor = {
		no_hardware_cursors = true,
	},
})
