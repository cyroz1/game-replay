#!/bin/bash
set -eu
cd "$(dirname "$0")"
monitor=${1:-DP-1}
[[ $monitor =~ ^[a-zA-Z0-9_.-]+$ ]] || exit 1
if ! command -v pactl >/dev/null || ! pactl -f json list sources >/dev/null; then
    echo "Audio settings require pactl with JSON support and a running PulseAudio-compatible server." >&2
    exit 1
fi
if ! /usr/bin/python3 -c "import PyQt6.QtWidgets"; then
    echo "Install PyQt6 for system Python (Debian: python3-pyqt6)." >&2
    exit 1
fi
if ! command -v paplay >/dev/null && ! command -v pw-play >/dev/null; then
    echo "shortcut sounds need paplay or pw-play. Gestures will still work." >&2
fi
for cue in completion-success outcome-success device-added device-removed dialog-error; do
    if [[ ! -r /usr/share/sounds/ocean/stereo/$cue.oga ]]; then
        echo "Missing $cue.oga. Install KDE Ocean sounds for all shortcut sounds." >&2
        break
    fi
done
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
systemctl --user enable game-replay-tray.service game-replay-xbox.service
systemctl --user restart game-replay-tray.service game-replay-xbox.service
