#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin"
apps="$HOME/.local/share/applications"

for cmd in mpvpaper fuzzel ffmpeg notify-send; do
  command -v "$cmd" >/dev/null || echo "Belum terpasang: $cmd"
done

mkdir -p "$bin" "$apps" "${LIVEWP_DIR:-$HOME/Videos/livewp}"
install -m 755 "$here"/bin/livewp-* "$bin/"
sed "s|@BIN@|$bin|" "$here/share/livewp.desktop" > "$apps/livewp.desktop"

echo "Selesai. Config Hyprland tidak diubah, contohnya ada di hypr/livewp.lua"
