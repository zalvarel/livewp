<img src="share/livewp.png" alt="livewp logo" width="120">

# livewp

A small live wallpaper manager for Hyprland. Switch video wallpapers from a menu or with `Alt+F1` to `Alt+F12`, no terminal needed.

[Bahasa Indonesia](README.id.md)

![livewp demo](docs/demo-fade.webp)

## Features

- Pick a video from a popup with thumbnails, or a plain fuzzel menu
- One shortcut per wallpaper
- `Alt+Shift+W` opens the menu, and closes it again
- Turn it on or off from the menu or the launcher
- Smooth fade between wallpapers (Lua config)
- The last wallpaper comes back after login
- Playback stops while windows cover the wallpaper, to save CPU and RAM
- Shrinks 4K videos to 1080p 30 fps
- Plain Bash scripts, no background service of its own

## Requirements

- Hyprland, with either a Lua or a `.conf` config
- `mpvpaper`, `fuzzel`, `ffmpeg`, `libnotify`
- Optional: `quickshell`, for the menu with thumbnails. Without it the menu uses fuzzel.

On Arch Linux:

```sh
paru -S --needed mpvpaper fuzzel ffmpeg libnotify
paru -S quickshell-git   # optional
```

## Install

```sh
git clone https://github.com/zalvarel/livewp.git
cd livewp
./install.sh
hyprctl reload
```

The installer asks before it touches your Hyprland config, and makes a backup first. Use `--hypr` or `--no-hypr` to skip the question.

## Quick start

1. Put some videos in `~/Videos/livewp/`
2. Shrink the big ones: `~/.local/bin/livewp-convert --all`
3. Assign the shortcuts: `~/.local/bin/livewp-slots`
4. Press `Alt+F1`, or open **Live Wallpaper** from your launcher

## Commands

The commands are installed to `~/.local/bin`. Add it to your `PATH` to run them by name.

| Command | What it does |
|---|---|
| `livewp-menu` | Open the menu. Run it again to close it |
| `livewp-set VIDEO` | Set a specific video |
| `livewp-toggle [on\|off\|status]` | Turn the live wallpaper on or off |
| `livewp-key 1` | Set the video on line 1 of `shortcut.txt` |
| `livewp-slots` | Rebuild `shortcut.txt` in alphabetical order |
| `livewp-list` | List your videos |
| `livewp-thumbs` | Make the menu thumbnails (the menu runs it for you) |
| `livewp-convert VIDEO [HEIGHT] [FPS]` | Shrink one video |
| `livewp-convert --all` | Shrink every video above 1080p |

## The menu

With Quickshell installed, `livewp-menu` opens a popup in the middle of the screen. It is a separate Quickshell instance, so it doesn't touch your shell config (Caelestia or other), and it quits when it closes, so it uses no memory in between.

| Key | What it does |
|---|---|
| Type | Search |
| Arrows | Move the selection |
| `Enter` or click | Set the wallpaper. Turns it on when it is off. The menu stays open |
| `Tab` or the switch | Turn the live wallpaper on or off |
| `Esc`, `Super+Q`, `Alt+Shift+W`, the × button or click outside | Close. The wallpaper and on/off stay as they are |
| `Alt+F1` to `Alt+F12` | Set that wallpaper, as usual |

While the menu is open, it asks Hyprland to send every key to the menu (a shortcuts inhibitor). So `Super+Q` closes the menu, not the window behind it. Other Hyprland shortcuts work again as soon as the menu closes.

Thumbnails are made once with ffmpeg and kept in `~/.cache/livewp/thumbs`. A thumbnail is made again when its video changes. The menu shows up right away, new thumbnails follow.

The menu is in English, or in Indonesian when your locale is `id` or `LIVEWP_LANG=id`.

## Shortcuts

To change the order, edit `~/Videos/livewp/shortcut.txt`: one file name per line, line 1 is `Alt+F1`.

When turned off, it stays off after login. Turn it on again, or pick any wallpaper.

`wallpaper.mp4` is a copy of the current wallpaper. Don't delete it or use that name for your own videos.

## Settings

| Variable | Default |
|---|---|
| `LIVEWP_DIR` | `~/Videos/livewp` |
| `LIVEWP_MPV_OPTS` | `no-audio loop hwdec=auto` |
| `LIVEWP_OVERLAP` | `1.2` (seconds both videos play during a switch) |
| `LIVEWP_COOLDOWN` | `3` (seconds before a shortcut works again) |
| `LIVEWP_LANG` | from your locale (`en` or `id`, menu language) |
| `LIVEWP_MENU` | empty (`fuzzel` always uses the fuzzel menu) |
| `LIVEWP_MENU_KEY` | `ALT + SHIFT + W` (set it when you change the menu shortcut, so the menu closes with it) |

## Troubleshooting

**The video doesn't show.** Another wallpaper program may be drawing on top. Stop `hyprpaper`, `swww` or similar. For Caelestia Shell, turn off its wallpaper in `~/.config/caelestia/shell.json`:

```json
{
  "background": {
    "wallpaperEnabled": false
  }
}
```

**The video stutters.** Run `livewp-convert --all`, or go lower with `livewp-convert VIDEO 720 24`.

**I need Alt+F4.** It is taken by wallpaper 4. Remove that shortcut in `~/.config/hypr/livewp.lua` or `livewp.conf`. Running the installer again restores it.

## Uninstall

```sh
./uninstall.sh
```

Your videos are kept.

## License

[MIT](LICENSE). Wallpaper videos are not included.
