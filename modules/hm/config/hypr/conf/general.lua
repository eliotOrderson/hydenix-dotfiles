-- Layout, look and feel: the hl.config block for this machine, required from hyprland.lua.
--
-- Scrolling is a built-in layout as of Hyprland 0.55 and takes every option the hyprscrolling
-- plugin used to. The plugin is not in nixpkgs 26.05, so there is nothing to load it from, and
-- nothing that needs loading: the old `plugin = ...scrolling.so` line plus the `plugin { ... }`
-- block collapse into the `scrolling` section below.
--
-- Each part of this configuration reads the few values it needs for itself rather than sharing them
-- with hyprland.lua: a required file is its own Lua scope, so a local declared in one part is not
-- visible in another. This mirrors how HyDE's own lua/ files are written.

local HOME = os.getenv("HOME")

hl.config({
	general = {
		layout = "scrolling",
	},
	scrolling = {
		column_width = 0.66,
		follow_focus = true,
		focus_fit_method = 1,
		fullscreen_on_one_column = true,
	},
	opengl = {
		nvidia_anti_flicker = true,
	},
	decoration = {
		-- Self_vibrance.frag is hard-linked into place by modules/hm/path.nix; Hyprland does not
		-- expand ~ inside a shader path, so it is spelled out.
		screen_shader = HOME .. "/.config/hypr/shaders/self_vibrance.frag",
		rounding = 10,
		active_opacity = 1.0,
		inactive_opacity = 0.85,
		fullscreen_opacity = 1.0,
		blur = {
			enabled = true,
			size = 5,
			passes = 3,
			new_optimizations = true,
			xray = true,
			contrast = 1.0,
			brightness = 1.0,
			vibrancy = 0.1,
			vibrancy_darkness = 0.0,
		},
		shadow = {
			enabled = true,
			range = 10,
			render_power = 2,
			color = "rgba(00000044)",
		},
	},
})
