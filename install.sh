#!/bin/bash
set -eu
cd "$(dirname "$0")"
monitor=${1:-DP-1}
[[ $monitor =~ ^[a-zA-Z0-9_.-]+$ ]] || exit 1
mkdir -p "$HOME"/{.local/bin,.local/share/applications,.config/systemd/user,Videos/Replays}
install -m755 bin/game-replay* "$HOME/.local/bin/"
install -m644 systemd/* "$HOME/.config/systemd/user/"
for entry in applications/*.desktop; do
    sed "s|@HOME@|$HOME|g" "$entry" > "$HOME/.local/share/$entry"
done
for unit in game-record game-replay; do
    sed -i "/^\[Service\]/a Environment=MONITOR=$monitor" "$HOME/.config/systemd/user/$unit.service"
done
kbuildsycoca6
systemctl --user daemon-reload
systemctl --user enable --now game-replay-tray.service game-replay-xbox.service
