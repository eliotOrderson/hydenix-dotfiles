-- Window rules for this machine, required from hyprland.lua.
--
-- One rule per old windowrulev2 line, but the size and the centring cannot be static rules: the wiki
-- defines size as resizing "a floating window" and warns that static effects are evaluated once, on a
-- window that is not floating yet, so both are silently dropped. The documented workaround is a
-- dispatch from an event listener, which is what the window.open handler below does.
-- https://wiki.hypr.land/configuring/core/rules/window-rules/
-- opacity changed shape in 0.55: the multi-value form marks each value with `override` to set it
-- absolutely instead of as a multiplier.

hl.window_rule({
	name = "floatkitty",
	match = { class = "^(floatkitty)$" },
	float = true,
	opacity = "0.70 override 0.70 override",
	stay_focused = true,
})
-- The floating terminal's geometry, and why it is not a size window rule.
--
-- The scrolling layout opens the window maximised (fullscreen = 1), and a maximised window is not
-- "a floating window": the wiki's size effect is defined as resizing one of those, and both the
-- resize and center dispatchers refuse a maximised window outright. So a size rule registers and
-- then does nothing, which is how this started. The state has to be cleared first, with mode =
-- "maximized" because maximised is the state it is in -- fullscreen_state({action = "unset"}) and a
-- mode-less fullscreen({action = "unset"}) both report ok and leave the state at 1.
--
-- A timer rather than the callback body: window.open runs before the window has its geometry, and
-- the resize below is lost if it runs there. The size is computed from the monitor because a
-- dispatcher has no monitor_w/monitor_h, unlike the rule expressions.
hl.on("window.open", function(w)
	if w == nil or w.class ~= "floatkitty" then
		return
	end
	hl.timer(function()
		hl.dispatch(hl.dsp.window.fullscreen({
			window = w,
			action = "unset",
			mode = "maximized",
		}))
		hl.dispatch(hl.dsp.window.resize({
			window = w,
			x = math.floor(w.monitor.width * 0.8),
			y = math.floor(w.monitor.height * 0.8),
		}))
		hl.dispatch(hl.dsp.window.center({ window = w }))
	end, { timeout = 150, type = "oneshot" })
end)
hl.window_rule({
	name = "chrome-opacity",
	match = { initial_class = "^(google-chrome)$" },
	opacity = "0.80 override 0.80 override",
})
hl.window_rule({
	name = "neovide-fullscreen",
	match = { class = "^(neovide)$" },
	fullscreen = true,
})
-- Pin chrome to workspace 8, and drop the terminal there with it.
hl.window_rule({
	name = "chrome-workspace",
	match = { initial_class = "^(google-chrome)$" },
	workspace = "8",
})
