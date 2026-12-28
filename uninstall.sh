#!/usr/bin/env bash
# Remove livewp. Videos are kept.
set -euo pipefail

hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"

pkill mpvpaper || true
pkill -f -- "$HOME/.local/share/livewp/menu" || true

for f in "$hypr/hyprland.lua" "$hypr/hyprland.conf"; do
  [[ -f "$f" ]] || continue
  if grep -qF '>>> livewp >>>' "$f" && grep -qF '<<< livewp <<<' "$f"; then
    tmp="$(mktemp)"
    sed '/>>> livewp >>>/,/<<< livewp <<</d' "$f" > "$tmp"
    cat "$tmp" > "$f"   # keeps symlinked dotfiles intact
    rm -f "$tmp"
    echo "Removed livewp from $f"
  fi
done

rm -f "$hypr/livewp.lua" "$hypr/livewp.conf"
for name in set list menu key slots convert toggle thumbs; do
  rm -f "$HOME/.local/bin/livewp-$name"
done
rm -f "$HOME/.local/share/applications/livewp.desktop"
rm -f "$HOME/.local/share/applications/livewp-toggle.desktop"
rm -f "${LIVEWP_DIR:-$HOME/Videos/livewp}/.off"
rm -rf "$HOME/.local/share/livewp" "${XDG_CACHE_HOME:-$HOME/.cache}/livewp"
rm -f "$HOME/.local/share/icons/hicolor/512x512/apps/livewp.png"
rm -f "$HOME/.local/share/icons/hicolor/scalable/apps/livewp.svg"

left="$(grep -RlE 'livewp-|mpvpaper' "$hypr" --include='*.lua' --include='*.conf' 2>/dev/null || true)"
if [[ -n "$left" ]]; then
  echo "Lines added by hand are still in:"
  echo "$left"
fi
echo "Done. Your videos were kept in ${LIVEWP_DIR:-$HOME/Videos/livewp}"
