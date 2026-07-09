-- User Hyprland config, migrated from hypr-user.conf to Lua.
-- (cursor + editor moved to hypr-vars.lua; the SUPER+Super_L launcher bind
--  is already provided by the default keybinds, so it's not repeated here.)

-- Startup: custom overview quickshell instance (was: exec-once = qs -c overview)
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c overview")
end)

-- fuzzel launcher (was: bind = SUPER, Space, exec, fuzzel)
hl.bind("SUPER + Space", hl.dsp.exec_cmd("fuzzel"))


hl.bind("SUPER + w", hl.dsp.exec_cmd("helium-browser"))

-- toggle the custom overview (was: bind = Super, TAB, exec, qs ipc -c overview call overview toggle)
hl.bind("SUPER + Tab", hl.dsp.exec_cmd("qs ipc -c overview call overview toggle"))

-- Silence the "started without start-hyprland" warning (we launch via UWSM, which is fine)
hl.config({
    misc = {
        disable_watchdog_warning = true,
    },
})
