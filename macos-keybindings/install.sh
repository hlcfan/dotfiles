#!/usr/bin/env bash
# Link the macOS shortcut files into Hyprland, GTK 3, Ghostty and Firefox.
set -euo pipefail

config="${XDG_CONFIG_HOME:-$HOME/.config}"
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
stamp="$(date +%Y%m%d%H%M%S)"

main() {
  link "$repo/hypr/macos.lua" "$config/hypr/macos.lua"
  link "$repo/hypr/gamemode.sh" "$config/hypr/gamemode.sh"
  load_in_hyprland "$config/hypr/hyprland.lua"
  bind_game_mode "$config/hypr/bindings.lua"
  link "$repo/gtk-3.0/gtk.css" "$config/gtk-3.0/gtk.css"
  link "$repo/ghostty/macos-keybindings" "$config/ghostty/macos-keybindings"
  load_in_ghostty "$config/ghostty/config"
  link_firefox

  echo "Done. Run 'hyprctl reload', then restart Firefox."
}

load_in_hyprland() {
  local file="$1"
  [[ -f $file ]] || { echo "skip    $file does not exist"; return; }
  grep -q '^require("hypr.macos")' "$file" && return
  if ! grep -q '^require("hypr.bindings")' "$file"; then
    echo "skip    add require(\"hypr.macos\") to $file yourself"
    return
  fi
  cp "$file" "$file.bak.$stamp"
  sed -i '/^require("hypr.bindings")/a require("hypr.macos") -- macOS shortcuts; remove this line to disable' "$file"
  echo "edit    $file"
}

bind_game_mode() {
  local file="$1"
  [[ -f $file ]] || { echo "skip    $file does not exist"; return; }
  grep -qE '^[^-]*gamemode\.sh' "$file" && return
  cp "$file" "$file.bak.$stamp"
  printf '\n-- Toggle reduced visual effects for gaming.\no.bind("SUPER + F1", "Game mode", os.getenv("HOME") .. "/.config/hypr/gamemode.sh")\n' >> "$file"
  echo "edit    $file"
}

load_in_ghostty() {
  local file="$1"
  [[ -f $file ]] || { echo "skip    $file does not exist"; return; }
  grep -q '^config-file = ?macos-keybindings' "$file" && return
  cp "$file" "$file.bak.$stamp"
  printf '\n# macOS shortcuts (Command = Super)\nconfig-file = ?macos-keybindings\n' >> "$file"
  echo "edit    $file"
}

# Link into the profile that each Firefox installation opens by default.
link_firefox() {
  local root profile found=false
  for root in "$HOME/.mozilla/firefox" "$config/mozilla/firefox"; do
    [[ -f $root/installs.ini ]] || continue
    while IFS= read -r profile; do
      [[ -d $root/$profile ]] || continue
      found=true
      link "$repo/firefox/user.js" "$root/$profile/user.js"
      link "$repo/firefox/customKeys.json" "$root/$profile/customKeys.json"
    done < <(sed -n 's/^Default=//p' "$root/installs.ini")
  done
  $found || echo "skip    no Firefox profile found; open Firefox once, then rerun"
}

# Replace dest with a link to src. Keep a copy of dest if its contents differ.
link() {
  local src="$1" dest="$2"
  [[ $(readlink -f "$dest") == "$src" ]] && return
  mkdir -p "$(dirname "$dest")"
  if [[ -e $dest ]] && ! cmp -s "$src" "$dest"; then
    cp "$dest" "$dest.bak.$stamp"
    echo "backup  $dest.bak.$stamp"
  fi
  ln -sfn "$src" "$dest"
  echo "link    $dest"
}

main "$@"
