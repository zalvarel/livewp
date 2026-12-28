<img src="share/livewp.png" alt="livewp logo" width="120">

# livewp

Pengelola live wallpaper sederhana untuk Hyprland. Ganti wallpaper video lewat menu atau tombol `Alt+F1` sampai `Alt+F12`, tanpa buka terminal.

[English](README.md)

![Demo livewp](docs/demo-fade.webp)

## Fitur

- Pilih video lewat popup dengan thumbnail, atau menu fuzzel biasa
- Satu tombol untuk satu wallpaper
- `Alt+Shift+W` membuka menu, pencet lagi untuk menutup
- Nyala/matikan lewat menu atau launcher, tetap mati setelah login
- Wallpaper terakhir menyala lagi setelah login
- Video berhenti saat tertutup jendela, supaya hemat CPU dan RAM
- Mengecilkan video 4K ke 1080p 30 fps

## Kebutuhan

- Hyprland, dengan config Lua atau `.conf`
- `mpvpaper`, `fuzzel`, `ffmpeg`, `libnotify`
- Opsional: `quickshell`, untuk menu dengan thumbnail. Tanpa itu, menu memakai fuzzel.

```sh
paru -S --needed mpvpaper fuzzel ffmpeg libnotify
paru -S quickshell-git   # opsional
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

## Menu

Kalau Quickshell terpasang, `livewp-menu` membuka popup di tengah layar. Jalankan lagi untuk menutupnya. Menu ini instance Quickshell sendiri, jadi config shell kamu (Caelestia atau lainnya) tidak diubah, dan prosesnya keluar saat menu ditutup.

| Tombol | Fungsi |
|---|---|
| Ketik | Cari |
| Panah | Pindah pilihan |
| `Enter` atau klik | Pasang wallpaper, otomatis menyala kalau sedang mati. Menu tetap terbuka |
| `Tab` atau tombol geser | Nyala/matikan live wallpaper |
| `Esc`, `Super+Q`, `Alt+Shift+W`, tombol ×, atau klik di luar | Tutup. Wallpaper dan status on/off tidak berubah |
| `Alt+F1` sampai `Alt+F12` | Pasang wallpaper itu, seperti biasa |

Selama menu terbuka, semua tombol dikirim ke menu, bukan ke Hyprland. Jadi `Super+Q` menutup menu, bukan jendela di belakangnya. Shortcut Hyprland lain normal lagi begitu menu ditutup. Kalau shortcut menu kamu ganti, isi juga `LIVEWP_MENU_KEY` dengan kombinasi yang sama.

Thumbnail dibuat sekali dengan ffmpeg dan disimpan di `~/.cache/livewp/thumbs`, lalu dibuat ulang kalau videonya berubah. Bahasa menu mengikuti locale, atau pakai `LIVEWP_LANG=id`.

Daftar perintah, pengaturan, dan solusi masalah ada di [README bahasa Inggris](README.md).

## Hapus

```sh
./uninstall.sh
```

Video tetap aman.

## Lisensi

[MIT](LICENSE). Video wallpaper tidak disertakan.
