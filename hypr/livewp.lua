-- Salin isi file ini ke config Lua Hyprland (0.55 ke atas).
local home = os.getenv("HOME")
local bin = home .. "/.local/bin"

-- Nyalakan wallpaper terakhir saat login
hl.on("hyprland.start", function()
    hl.exec_cmd(bin .. "/livewp-set wallpaper.mp4")
end)

-- Alt+F1 sampai Alt+F12
for i = 1, 12 do
    hl.bind("ALT + F" .. i, hl.dsp.exec_cmd(bin .. "/livewp-key " .. i))
end
