# Changelog

## 1.4.0

- New menu with thumbnails, made with Quickshell: search, `F1`-`F12` badges, the current wallpaper marked, and an on/off switch
- Keyboard: arrows to move, `Enter` to set, `Tab` for on/off, `Esc` to close
- Running `livewp-menu` again closes the menu
- `livewp-thumbs`: thumbnails made once with ffmpeg, cached in `~/.cache/livewp/thumbs`
- Menu in English, or Indonesian with an `id` locale or `LIVEWP_LANG=id`
- Quickshell is optional: without it the menu is still fuzzel, also with `LIVEWP_MENU=fuzzel`

## 1.3.0

- `livewp-toggle`: turn the live wallpaper on or off, from the launcher, the menu or `Alt+Shift+W`
- When turned off, it stays off after login

## 1.2.0

- Smooth switching: the new video starts on top of the old one, no more blank screen
- Fade animation for wallpapers in the Lua config
- Shortcuts have a 3 second cooldown: extra key presses are ignored, not queued
- Pressing the shortcut of the current wallpaper does nothing

## 1.1.0

- Installer can add autostart and shortcuts to Hyprland, with a backup
- Support for both `hyprland.lua` and `hyprland.conf`
- `uninstall.sh`
- English README and messages, Indonesian README in `README.id.md`
- App icon and demo in the README
- MIT license

## 1.0.0

- First release: menu, shortcuts and video converter
