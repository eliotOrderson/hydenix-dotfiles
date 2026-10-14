-- Machine-specific additions for the laptop.
--
-- Only linked on the laptop; hyprland.lua pulls it in with an optional require, so the desktop
-- simply does not find it.
--
-- Super+M toggles the touchpad. The marker file the helper keeps can drift from the compositor's
-- actual state (a suspend, or a session that started with the touchpad already off), so
-- Super+Shift+M resets it and the login hook does the same.

local MOD = "SUPER"

hl.bind(MOD .. " + M", hl.dsp.exec_cmd("touchpad-toggle"), {
	description = "[Hardware Controls] toggle touchpad",
})
hl.bind(MOD .. " + SHIFT + M", hl.dsp.exec_cmd("touchpad-toggle reset"), {
	description = "[Hardware Controls] reset touchpad state",
})

hl.on("hyprland.start", function()
	hl.exec_cmd("touchpad-toggle reset")
end)
