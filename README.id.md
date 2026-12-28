<img src="share/livewp.png" alt="livewp logo" width="120">

# livewp

Pengelola live wallpaper sederhana untuk Hyprland. Ganti wallpaper video lewat menu atau tombol `Alt+F1` sampai `Alt+F12`, tanpa buka terminal.

[English](README.md)

![Demo livewp](docs/demo-fade.webp)

## Fitur

- Pilih video lewat menu di launcher
- Satu tombol untuk satu wallpaper
- Nyala/matikan lewat launcher, menu, atau `Alt+Shift+W`, tetap mati setelah login
- Wallpaper terakhir menyala lagi setelah login
- Video berhenti saat tertutup jendela, supaya hemat CPU dan RAM
- Mengecilkan video 4K ke 1080p 30 fps

## Kebutuhan

- Hyprland, dengan config Lua atau `.conf`
- `mpvpaper`, `fuzzel`, `ffmpeg`, `libnotify`

```sh
paru -S --needed mpvpaper fuzzel ffmpeg libnotify
```

## Instalasi

```sh
git clone https://github.com/zalvarel/livewp.git
cd livewp
./install.sh
hyprctl reload
```

Installer bertanya dulu sebelum mengubah config Hyprland, dan membuat backup. Pakai `--hypr` atau `--no-hypr` untuk melewati pertanyaannya.

## Mulai cepat

1. Taruh video di `~/Videos/livewp/`
2. Kecilkan yang besar: `~/.local/bin/livewp-convert --all`
3. Atur tombolnya: `~/.local/bin/livewp-slots`
4. Tekan `Alt+F1`, atau buka **Live Wallpaper** dari launcher

Daftar perintah, pengaturan, dan solusi masalah ada di [README bahasa Inggris](README.md).

## Hapus

```sh
./uninstall.sh
```

Video tetap aman.

## Lisensi

[MIT](LICENSE). Video wallpaper tidak disertakan.
