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

-- Alt+Shift+W opens the menu, and closes it again. On/off is in the menu.
-- Changed this key? Set the same in LIVEWP_MENU_KEY, the menu closes with it.
hl.bind("ALT + SHIFT + W", hl.dsp.exec_cmd(bin .. "/livewp-menu"))

-- Fade between wallpapers. Other styles: "popin 80%", "slide left"
hl.layer_rule({
    match = { namespace = "^mpvpaper$" },
    animation = "fade",
})

-- Close the old wallpaper at once, or it flashes on top of the new one.
-- This also removes the closing fade of other layers, such as menus.
hl.animation({ leaf = "fadeLayersOut", enabled = false })
