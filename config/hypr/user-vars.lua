-- Pinkscale user variable overrides.
-- Merged over variables.lua by hyprland.lua at startup.
return {
    -- Apps
    terminal      = "kitty",
    browser       = "zen-browser",
    editor        = "codium",
    fileExplorer  = "dolphin",
    audioSettings = "pavucontrol",

    -- Look: hard corners, tight gaps, no shadow, light blur
    windowRounding      = 0,
    windowBorderSize    = 2,
    windowGapsIn        = 8,
    windowGapsOut       = 16,
    singleWindowGapsOut = 16,
    shadowEnabled       = false,
    blurSize            = 3,
    blurPasses          = 2,

    -- Keybinds
    kbTerminal             = "SUPER + Q",
    kbCloseWindow          = "SUPER + C",
    kbToggleWindowFloating = "SUPER + V",
    kbLauncher             = "ALT + Space",
    kbScreenshotRegion     = "SUPER + SHIFT + P",
    kbScreenshotFreeze     = "SUPER + CTRL + P",
    kbScreenshot           = "SUPER + ALT + P",
    kbEditor               = "SUPER + ALT + C",
    kbClipboard            = "SUPER + SHIFT + V",
}
