-- Optional Noctalia keybinds.
--
-- Load this from ~/.config/caelestia/hypr-user.lua with:
--
--   pcall(dofile, os.getenv("HOME") .. "/.config/noctalia/hypr-binds.lua")
--
-- Every binding goes through noctalia-dispatch, which is a no-op while
-- Caelestia is running, so these keys stay free for the normal setup.

local home = os.getenv("HOME")
local function noctalia(args)
    return hl.dsp.exec_cmd(home .. "/.local/bin/noctalia-dispatch " .. args)
end

hl.bind("SUPER + Space", noctalia("panel-toggle launcher"))
hl.bind("SUPER + SHIFT + Space", noctalia("panel-toggle control-center"))
hl.bind("SUPER + Escape", noctalia("panel-toggle session"))
hl.bind("SUPER + SHIFT + Escape", noctalia("session lock"))
hl.bind("SUPER + B", noctalia("panel-toggle wallpaper"))
hl.bind("SUPER + SHIFT + B", noctalia("panel-toggle clipboard"))
