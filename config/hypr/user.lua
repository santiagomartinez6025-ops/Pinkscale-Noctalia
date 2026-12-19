-- Pinkscale user config: workspace layout, special-workspace apps and the
-- Noctalia desktop-widget hooks. Loaded by hyprland.lua.

-- VSCodium always opens on workspace 3.
hl.on("window.open", function(w)
    if w.class == "codium" then
        hl.dispatch(hl.dsp.window.move({ workspace = 3, follow = false, window = w }))
    end
end)

-- Web on 2, VSCodium on 3.
hl.window_rule({ name = "zen-ws2", match = { class = "^([Zz]en.*)$" }, workspace = "2 silent" })
hl.window_rule({ name = "codium-ws3", match = { class = "^(codium)$" }, workspace = "3 silent" })

-- VMs and Cisco on 4.
hl.window_rule({
    name = "ws4-vm-cisco",
    match = { class = "^(virt-manager|virt-viewer|remote-viewer|.*[Pp]acket.*|.*[Tt]racer.*)$" },
    workspace = "4",
})

-- Wi-Fi popup.
hl.window_rule({
    name = "wifi-popup",
    match = { class = "^(popup-wifi)$" },
    float = true,
    center = true,
    size = "monitor_w*0.45 monitor_h*0.6",
})

-- ZapFast lives in the communication special workspace.
hl.window_rule({
    name = "zapfast-communication",
    match = { class = "^(zapfast)$" },
    workspace = "special:communication silent",
})

-- Spotify TUI lives in the music special workspace.
hl.window_rule({
    name = "spotify-tui-music",
    match = { class = "^(spt-music)$" },
    workspace = "special:music silent",
})

-- Launch the dashboard apps and ZapFast once Hyprland has started.
hl.on("hyprland.start", function()
    local home = os.getenv("HOME")
    hl.exec_cmd("[ -x " .. home .. "/.local/bin/dash-start ] && " .. home .. "/.local/bin/dash-start")
    hl.exec_cmd("[ -x " .. home .. "/.local/bin/zapfast ] && " .. home .. "/.local/bin/zapfast")
end)

-- Noctalia desktop widgets are layer surfaces, so Hyprland draws them on every
-- workspace. Show them on workspace 1 and hide them everywhere else.
hl.on("workspace.active", function(ws)
    local id = ws and ws.id or (hl.get_active_workspace() and hl.get_active_workspace().id)
    if id == 1 then
        hl.exec_cmd("noctalia msg desktop-widgets-show")
    else
        hl.exec_cmd("noctalia msg desktop-widgets-hide")
    end
end)

-- At login the workspace is restored before Noctalia exists, so the event above
-- cannot hide the widgets yet. Sync once Noctalia's IPC is reachable.
hl.on("hyprland.start", function()
    hl.exec_cmd("command -v noctalia-dashboard-sync >/dev/null 2>&1 && noctalia-dashboard-sync")
end)
