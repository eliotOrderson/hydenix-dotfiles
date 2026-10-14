-- What this machine turns off, required from hyprland.lua.
--
-- The idle daemon is not wanted here. This used to be `hydenix.hm.hyprland.hypridle.enable`,
-- which stopped the configuration file from being deployed; that option is gone, and HyDE now
-- starts hypridle from its own start_up.lua.
--
-- Clearing the command works because HyDE reads hyde.config.start at the moment the session
-- starts, not while it loads, and this file runs after the table is populated: an empty command
-- makes HyDE's own check_exec skip the entry, so nothing registers the unit.
hyde.config.start.idle_daemon = ""
