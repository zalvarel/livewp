#!/usr/bin/env bash
# Install livewp for the current user.
# Usage: ./install.sh [--hypr | --no-hypr]
#   --hypr     add autostart and Alt+F1..F12 to the Hyprland config
#   --no-hypr  leave the Hyprland config alone
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin"
apps="$HOME/.local/share/applications"
icons="$HOME/.local/share/icons/hicolor/512x512/apps"
menu="$HOME/.local/share/livewp/menu"
hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
mode="ask"

case "${1:-}" in
  "") ;;
  --hypr) mode="yes" ;;
  --no-hypr) mode="no" ;;
  *) sed -n '2,5s/^# //p' "${BASH_SOURCE[0]}"; exit 1 ;;
esac

missing=()
for cmd in mpvpaper ffmpeg notify-send; do
  command -v "$cmd" >/dev/null || missing+=("$cmd")
done
# The menu needs Quickshell or fuzzel. Quickshell gives the thumbnail popup.
if ! command -v qs >/dev/null && ! command -v fuzzel >/dev/null; then
  missing+=("fuzzel")
fi
if (( ${#missing[@]} )); then
  echo "Missing programs: ${missing[*]}"
  echo "On Arch: paru -S --needed mpvpaper fuzzel ffmpeg libnotify"
fi
if ! command -v qs >/dev/null; then
  echo "Optional: install quickshell for the menu with thumbnails, fuzzel is used until then."
fi

mkdir -p "$bin" "$apps" "$icons" "$menu" "${LIVEWP_DIR:-$HOME/Videos/livewp}"
install -m 755 "$here"/bin/livewp-* "$bin/"
rm -f -- "$menu"/*.qml
install -m 644 "$here"/share/livewp/menu/*.qml "$menu/"
install -m 644 "$here/share/livewp.png" "$icons/livewp.png"
for app in livewp livewp-toggle; do
  sed "s|@BIN@|$bin|; s|@ICON@|$icons/livewp.png|" "$here/share/$app.desktop" > "$apps/$app.desktop"
done
echo "Installed commands to $bin"

# Hyprland reads hyprland.lua when it exists, otherwise hyprland.conf.
if [[ -f "$hypr/hyprland.lua" ]]; then
  main="$hypr/hyprland.lua"; ext="lua"; mark="--"
  line='require("livewp")'
elif [[ -f "$hypr/hyprland.conf" ]]; then
  main="$hypr/hyprland.conf"; ext="conf"; mark="#"
  line="source = $hypr/livewp.conf"
else
  echo "No Hyprland config found, see the hypr/ folder for examples."
  exit 0
fi

if grep -qF ">>> livewp >>>" "$main"; then
  install -m 644 "$here/hypr/livewp.$ext" "$hypr/livewp.$ext"
  echo "Hyprland config already set up, updated livewp.$ext"
  exit 0
fi

# Avoid double shortcuts when they were added by hand.
found="$(grep -RlE 'livewp-|mpvpaper' "$hypr" --include='*.lua' --include='*.conf' \
  --exclude="livewp.*" 2>/dev/null || true)"
if [[ -n "$found" ]]; then
  echo "Hyprland config left unchanged, it already mentions livewp or mpvpaper in:"
  echo "$found"
  exit 0
fi

if [[ "$mode" == "ask" ]]; then
  mode="no"
  if [[ -t 0 ]]; then
    read -rp "Add autostart and Alt+F1..F12 to $main? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] && mode="yes"
  fi
fi
if [[ "$mode" == "no" ]]; then
  echo "Hyprland config left unchanged. Run ./install.sh --hypr to add shortcuts."
  exit 0
fi

backup="$main.livewp-$(date +%Y%m%d-%H%M%S).bak"
cp -- "$main" "$backup"
install -m 644 "$here/hypr/livewp.$ext" "$hypr/livewp.$ext"
[[ -z "$(tail -c 1 "$main")" ]] || echo >> "$main"
printf '%s >>> livewp >>>\n%s\n%s <<< livewp <<<\n' "$mark" "$line" "$mark" >> "$main"
echo "Updated $main (backup: $backup)"
echo "Run: hyprctl reload"
