local vars = require("variables")

-- Themes
hl.env("QT_QPA_PLATFORMTHEME", "qtengine")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("XCURSOR_THEME", vars.cursorTheme)
hl.env("XCURSOR_SIZE", vars.cursorSize)

-- Toolkit backends
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("SDL_VIDEODRIVER", "wayland,x11,windows")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- XDG specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-- Others
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")

-- Make per-user tools visible to everything Hyprland spawns. The session
-- started by SDDM does not include ~/.local/bin in PATH, which silently broke
-- every keybind that calls `noctalia` or another local helper.
local home = os.getenv("HOME") or ""
local local_bin = home .. "/.local/bin"
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
if local_bin ~= "" and not path:find(local_bin, 1, true) then
    hl.env("PATH", local_bin .. ":" .. path)
end
