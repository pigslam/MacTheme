#!/usr/bin/env bash
set -euo pipefail
dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp "$dir"/setup{,-bash}.sh "$tmp/"
run() {
  env -i HOME="$tmp" PATH="$PATH" "$@" bash "$tmp/setup.sh"
}
# Headless installation without any GNOME files.
run
grep -Fx 'set enable-bracketed-paste on' "$tmp/.inputrc"
grep -F '# Josh shell colors' "$tmp/.bashrc"
cp "$tmp/.bashrc" "$tmp/original"
printf '%s\n' 'echo desktop >> "$HOME/runs"' > "$tmp/deploy-mactahoe.sh"
run DISPLAY=:0 XDG_CURRENT_DESKTOP=KDE
run DISPLAY=:10 XDG_CURRENT_DESKTOP=GNOME SSH_CONNECTION=remote
run XDG_CURRENT_DESKTOP=GNOME
run XDG_SESSION_TYPE=tty DISPLAY=:0 XDG_CURRENT_DESKTOP=GNOME
env -i HOME="$tmp" PATH="$PATH" DISPLAY=:0 XDG_CURRENT_DESKTOP=GNOME bash "$tmp/setup.sh" --shell-only
test ! -e "$tmp/runs"
run WAYLAND_DISPLAY=wayland-0 XDG_CURRENT_DESKTOP=ubuntu:GNOME
run DISPLAY=:0 XDG_SESSION_DESKTOP=gnome
test "$(wc -l < "$tmp/runs")" -eq 2
cmp "$tmp/original" "$tmp/.bashrc"
echo 'Setup routing checks passed.'
