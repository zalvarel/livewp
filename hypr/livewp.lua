-- livewp: live wallpaper autostart and shortcuts (Hyprland 0.55+)
local bin = os.getenv("HOME") .. "/.local/bin"

-- Restore the last wallpaper on login
hl.on("hyprland.start", function()
    hl.exec_cmd(bin .. "/livewp-set wallpaper.mp4")
end)

-- Alt+F1 to Alt+F12
for i = 1, 12 do
    hl.bind("ALT + F" .. i, hl.dsp.exec_cmd(bin .. "/livewp-key " .. i))
end
