local driver = io.open("/proc/driver/nvidia/version", "r")
if driver then
	driver:close()
	hl.env("LIBVA_DRIVER_NAME", "nvidia")
	hl.env("GBM_BACKEND", "nvidia-drm")
	hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
	hl.config({
		cursor = {
			no_hardware_cursors = true,
		},
	})
end
