-- Hyprland loads this file when it is started without a config, and it prefers
-- it over hyprland.conf. HyDE loads it too, last, as the override layer below.
-- The block keeps the two apart: hyde.lua sets `hyde` on its first line, so it
-- runs only when this file is the entry point and HyDE has not been loaded.
-- Removing it leaves a session with a cursor and nothing else.
if not hyde then
	local share = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")
	local entry = share .. "/hypr/hyde.lua"
	local handle = io.open(entry, "r")
	if not handle then
		error("HyDE is not installed at " .. entry .. ". Run install.sh -r, or point Hyprland at your own config.")
	end
	handle:close()
	dofile(entry)
end

-- Hyprland configuration for this machine. This file is the entry point and holds nothing but the
-- guard above and the requires below; the configuration itself lives in conf/.
--
-- HyDE loads this file last: its own modules and keybinds are already in place by the time this
-- runs, so anything set here wins. That is also why it lives in the repository and is hard-linked
-- into ~/.config/hypr/ by modules/hm/path.nix: HyDE never writes it, and a file the compositor
-- reads on every reload is not something to keep inside a Nix string. The conf/ directory beside it
-- is linked the same way.
--
-- Each require is a separate Lua scope, so a syntax or runtime error in one part aborts that part
-- and leaves the others running -- the reason the wiki recommends splitting a config this way. A
-- require whose module is *missing* is the one case that throws in this file instead; that is
-- deliberate, because a part that never ran is a section of the configuration that silently does
-- nothing.
--
-- Ported from the `hydenix.hm.hyprland.extraConfig` option, which no longer exists. HyDE v26.08.21
-- moved the Hyprland configuration from hyprlang to Lua; the hyprlang fragments this replaces are
-- in the git history.

require("conf.general") -- layout, look and feel
require("conf.window_rules") -- window rules and the floating terminal's geometry
require("conf.keybinds") -- unbinds, binds, layout messages
require("conf.session") -- HyDE session commands this machine turns off

-- The laptop links a file beside this one (laptop.lua, which adds the touchpad binds) and the
-- desktop does not, so the require has to tolerate the module being absent. Resolution goes
-- through package.path, which HyDE extends with ~/.config/hypr.
pcall(require, "laptop")
