-- Keybindings for this machine, required from hyprland.lua.
--
-- Replacing one of HyDE's binds means binding the same combination again. HyDE only treats it as
-- the same bind when the flags match too, so a bind that leaves a `repeating` or `locked` behind
-- leaves both firing. Where this config deliberately wants no bind at all, hl.unbind says so.
--
-- The window and shader helpers at the top used to be shell scripts on PATH (windows-control and
-- shader-toggle, built by modules/hm/script.nix). They only read Hyprland's state, reasoned about
-- it and dispatched, which is exactly what the Lua API exposes, so they are bind functions now: no
-- hyprctl, no jq, no fork per keypress, and a change here needs a reload rather than a rebuild.
-- They are declared before the binds that call them because a required file is its own Lua scope:
-- locals do not leak into HyDE's tables, and a `local function` is not visible above its definition.
--
-- touchpad-toggle stays a shell script on purpose: hl can set a device but cannot enumerate
-- devices, and that script has to look the touchpad's node names up.

local MOD = "SUPER"
local HOME = os.getenv("HOME")
local BROWSER = "google-chrome-stable"

-- HyDE puts the terminal on MOD + T and the app finder on MOD + A; this machine uses MOD + Return
-- for the terminal and MOD + D for the launcher instead.
hl.unbind(MOD .. " + T")
hl.unbind(MOD .. " + A")

-- ---------------------------------------------------------------------------
-- helpers
-- ---------------------------------------------------------------------------

-- MOD + C replaces HyDE's text editor bind and MOD + L its session lock. Both are plain binds on
-- HyDE's side, so rebinding here is enough and the old ones are replaced rather than shadowed.
local function bind(combo, cmd, description)
	hl.bind(combo, hl.dsp.exec_cmd(cmd), { description = description })
end

local function notify(text, timeout)
	hl.notification.create({ text = text, timeout = timeout or 3000 })
end

-- The dispatchers take a window selector, and "pid:<n>" is the one that survives the window being
-- on another workspace, which is the whole point of the hidden-window stack below.
local function by_pid(pid)
	return "pid:" .. tostring(pid)
end

-- Windows are matched the way the script did: current class first, then initial class, and only if
-- nothing matched either does the caller launch the program.
local function find_window(class)
	local windows = hl.get_windows()
	for _, w in ipairs(windows) do
		if w.class == class then
			return w
		end
	end
	for _, w in ipairs(windows) do
		if w.initial_class == class then
			return w
		end
	end
	return nil
end

-- Focus what is already there, or start it. `goto_workspace` is for a window that belongs to a fixed
-- workspace (chrome): the bind switches to that workspace rather than moving the window around.
-- Without it the bind is a dropdown -- the window hides to its own spare workspace, and comes
-- back focused on the workspace in view.
local function focus_or_launch(opts)
	local w = find_window(opts.class)
	if w == nil then
		hl.exec_cmd(opts.cmd)
		return
	end

	local selector = by_pid(w.pid)
	if opts.goto_workspace then
		hl.dispatch(hl.dsp.focus({ workspace = opts.workspace }))
		return
	end

	local active = hl.get_active_workspace()
	if active == nil then
		return
	end

	if w.workspace ~= nil and w.workspace.id == active.id then
		hl.dispatch(hl.dsp.window.move({ workspace = opts.workspace, follow = false, window = selector }))
	else
		hl.dispatch(hl.dsp.window.move({ workspace = active.id, follow = false, window = selector }))
		hl.dispatch(hl.dsp.focus({ window = selector }))
	end
end

-- Hide and show the focused window through a stack of pids in /tmp, which is the one piece of state
-- the old script kept on disk. Hyprland remembers a window's workspace once it is moved to the
-- hidden one, so only the order is ours to keep.
local HIDDEN_WORKSPACE = 88
local STACK_FILE = "/tmp/hide_window_pid_stack.txt"

local function stack_read()
	local lines = {}
	local handle = io.open(STACK_FILE, "r")
	if handle == nil then
		return lines
	end
	for line in handle:lines() do
		if line ~= "" then
			lines[#lines + 1] = line
		end
	end
	handle:close()
	return lines
end

local function stack_write(lines)
	local handle = io.open(STACK_FILE, "w")
	if handle == nil then
		return
	end
	for _, line in ipairs(lines) do
		handle:write(line, "\n")
	end
	handle:close()
end

local function hide_focused()
	local w = hl.get_active_window()
	if w == nil then
		return
	end
	-- A class carrying "float" is this config's own scratch-style window (the dropdown terminal, the
	-- floating kitty); hiding one of those to the hidden workspace is never what the key was for.
	if w.class:lower():find("float", 1, true) ~= nil then
		notify('Cannot hide this window: its class carries "float".', 10000)
		return
	end

	hl.dispatch(hl.dsp.window.move({
		workspace = HIDDEN_WORKSPACE,
		follow = false,
		window = by_pid(w.pid),
	}))
	local lines = stack_read()
	lines[#lines + 1] = tostring(w.pid)
	stack_write(lines)
end

local function show_hidden()
	local lines = stack_read()
	if #lines == 0 then
		return
	end

	local pid = lines[#lines]
	local active = hl.get_active_workspace()
	if active == nil then
		return
	end

	hl.dispatch(hl.dsp.window.move({ workspace = active.id, follow = false, window = by_pid(pid) }))
	hl.dispatch(hl.dsp.focus({ window = by_pid(pid) }))

	-- The entry is dropped only after the window is back, so a dispatch that fails leaves it on the
	-- stack to try again rather than losing the window.
	lines[#lines] = nil
	stack_write(lines)
end

local SHADER_DIR = (os.getenv("XDG_CONFIG_HOME") or (HOME .. "/.config")) .. "/hypr/shaders"
local VIBRANCE_SHADER = SHADER_DIR .. "/self_vibrance.frag"

-- HyDE ships disable.frag beside the shader, and "[[EMPTY]]" is what its own selector falls back to
-- when that file is not there.
local function noop_shader()
	local path = SHADER_DIR .. "/disable.frag"
	local handle = io.open(path, "r")
	if handle == nil then
		return "[[EMPTY]]"
	end
	handle:close()
	return path
end

-- Flips the live option with hl.config, the way the script it replaces did with `hyprctl keyword`:
-- the value in conf/general.lua decides again after a reload.
local function toggle_shader()
	local current = tostring(hl.get_config("decoration.screen_shader") or "")
	local enabled = current:find("self_vibrance", 1, true) ~= nil
	hl.config({ decoration = { screen_shader = enabled and noop_shader() or VIBRANCE_SHADER } })
	notify("Screen shader: " .. (enabled and "off" or "on · vibrance"))
end

-- ---------------------------------------------------------------------------
-- binds
-- ---------------------------------------------------------------------------

-- mainMod + \ opens a centred floating kitty; the physical key is used because the layout maps \
-- to a different code on this keyboard. The geometry comes from the window.open handler in
-- conf/window_rules.lua, not from a `[centerwindow 1]` prefix -- Hyprland strips such a prefix and
-- never parsed it as a rule.
for _, combo in ipairs({ MOD .. " + code:51", "ALT + code:51" }) do
	hl.bind(combo, function()
		focus_or_launch({ class = "floatkitty", cmd = "kitty --class floatkitty", workspace = 66 })
	end, { description = "[Launcher|Apps] floating terminal" })
end

bind(MOD .. " + Return", "kitty", "[Launcher|Apps] terminal emulator")
-- The launcher script is spelled out instead of left to PATH. HyDE's session only adds
-- ~/.local/bin (Configs/.config/uwsm/env.d/00-hyde.sh) and ~/.local/lib (hyde.path.lib in the Lua
-- config), while rofilaunch.sh sits one level deeper in ~/.local/lib/hyde. HyDE's own binds never
-- notice, because they go through `hyde-shell` and that does live in ~/.local/bin.
bind(
	MOD .. " + D",
	"pkill -x rofi || " .. HOME .. "/.local/lib/hyde/rofilaunch.sh d",
	"[Launcher|Apps] application launcher"
)
-- Chrome lives on workspace 8 (see conf/window_rules.lua), and this goes there rather than starting
-- a second browser: `goto_workspace` switches there, and only runs the command when there is no
-- chrome window at all.
hl.bind(MOD .. " + C", function()
	focus_or_launch({ class = "google-chrome", cmd = BROWSER, workspace = 8, goto_workspace = true })
end, { description = "[Launcher|Apps] browser" })
-- Was `hyprctl dispatch fullscreen 1`, which 0.55 parses as Lua and rejects. The old config bound a
-- bare `fullscreen`, so the dispatcher takes no argument either.
hl.bind(MOD .. " + F", hl.dsp.window.fullscreen(), { description = "[Window Management] fullscreen" })

hl.bind(MOD .. " + CONTROL + U", hide_focused, { description = "[Window Management] hide focused window" })
hl.bind(MOD .. " + CONTROL + I", show_hidden, { description = "[Window Management] show focused window" })

hl.bind(MOD .. " + SHIFT + C", toggle_shader, {
	description = "[Utilities] toggle screen shader (vibrance)",
})

-- Scrolling layout: focus movement, column swapping, resizing and promoting. These were
-- `layoutmsg` calls, which is now hl.dsp.layout with the same arguments.
local function layout(msg, description)
	hl.bind(MOD .. " + " .. msg.key, hl.dsp.layout(msg.arg), { description = description })
end

for _, m in ipairs({
	{ key = "H", arg = "focus l", desc = "focus left" },
	{ key = "L", arg = "focus r", desc = "focus right" },
	{ key = "K", arg = "focus u", desc = "focus up" },
	{ key = "J", arg = "focus d", desc = "focus down" },
}) do
	layout({ key = m.key, arg = m.arg }, "[Window Management|Change focus] " .. m.desc)
end

-- MOD + SHIFT + H/L swap the column either way along the tape. The old config also had a
-- `hyprctl dispatch swapwindow` on the same two combinations; that pair is dropped rather than
-- carried over, because two binds cannot share a combination and the layout-native one is the
-- operation a scrolling workspace needs.
for _, m in ipairs({
	{ key = "H", arg = "swapcol l", desc = "move column left" },
	{ key = "L", arg = "swapcol r", desc = "move column right" },
}) do
	layout({ key = "SHIFT + " .. m.key, arg = m.arg }, "[Window Management] " .. m.desc)
end

-- Up and down have no scrolling equivalent, so these keep the window-swap dispatcher they had. The
-- dispatcher form changed with 0.55's Lua API; `direction` is the same argument hl.dsp.focus takes.
hl.bind(
	MOD .. " + SHIFT + K",
	hl.dsp.window.swap({ direction = "up" }),
	{ description = "[Window Management] swap window up" }
)
hl.bind(
	MOD .. " + SHIFT + J",
	hl.dsp.window.swap({ direction = "down" }),
	{ description = "[Window Management] swap window down" }
)

layout({ key = "R", arg = "colresize +conf" }, "[Scrolling] cycle column width")
layout({ key = "Y", arg = "promote" }, "[Scrolling] promote window to its own column")
layout({ key = "Equal", arg = "fit active" }, "[Scrolling] fit active column into view")
