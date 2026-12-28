# livewp

Pengelola live wallpaper sederhana untuk Hyprland. Ganti wallpaper video lewat menu atau tombol `Alt+F1` sampai `Alt+F12`, tanpa buka terminal.

Dibuat dan dipakai di Arch Linux + Hyprland + Caelestia Shell.

## Fitur

- Menu pilih video, bisa dibuka dari launcher
- Satu tombol untuk satu wallpaper
- Wallpaper terakhir otomatis menyala lagi setelah login
- Video berhenti saat tertutup jendela supaya hemat CPU dan RAM
- Pengecil video 4K ke 1080p 30 fps

## Kebutuhan

- Hyprland 0.55 ke atas (config Lua)
- `mpvpaper`, `fuzzel`, `ffmpeg`, `libnotify`

```sh
paru -S --needed mpvpaper fuzzel ffmpeg libnotify
```

## Instalasi

```sh
./install.sh
```

Lalu salin isi [`hypr/livewp.lua`](hypr/livewp.lua) ke config Hyprland, dan jalankan `hyprctl reload`.

Kalau memakai Caelestia Shell, matikan wallpaper bawaannya di `~/.config/caelestia/shell.json` supaya videonya tidak tertutup:

```json
{
  "background": {
    "wallpaperEnabled": false
  }
}
```

## Cara pakai

Taruh video di `~/Videos/livewp/`, lalu:

| Perintah | Fungsi |
|---|---|
| `livewp-menu` | Pilih wallpaper lewat menu |
| `livewp-set VIDEO` | Pasang video tertentu |
| `livewp-key 1` | Pasang video di baris 1 `shortcut.txt` |
| `livewp-slots` | Susun ulang `shortcut.txt` sesuai abjad |
| `livewp-convert VIDEO [TINGGI] [FPS]` | Kecilkan satu video |
| `livewp-convert --all` | Kecilkan semua video di atas 1080p |

Urutan tombol diatur di `~/Videos/livewp/shortcut.txt`, satu nama file per baris. Baris 1 untuk `Alt+F1`, dan seterusnya.

`wallpaper.mp4` adalah salinan video yang sedang dipakai. Jangan dihapus dan jangan dipakai sebagai nama video asli.

## Pengaturan

| Variabel | Bawaan |
|---|---|
| `LIVEWP_DIR` | `~/Videos/livewp` |
| `LIVEWP_MPV_OPTS` | `no-audio loop hwdec=auto` |

## Catatan

- `Alt+F4` ikut terpakai. Lewati angka 4 di `hypr/livewp.lua` kalau masih dibutuhkan.
- Video wallpaper tidak disertakan di repo ini.
