#!/bin/bash
set -eu
cd "$(dirname "$0")"
app=com.dec05eba.gpu_screen_recorder
cli=(flatpak run --command=gsr-ui-cli "$app")
units="$HOME/.config/systemd/user"
native="$HOME/.var/app/$app/config/gpu-screen-recorder/config_ui"
autostart="$HOME/.config/autostart/gpu-screen-recorder-ui.desktop"
for option in "$@"; do
    case "$option" in
        --import-legacy|--hotkeys) ;;
        *) echo "Usage: ./install.sh [--import-legacy] [--hotkeys]" >&2; exit 1 ;;
    esac
done
flatpak info "$app" >/dev/null
if systemctl --user is-active --quiet game-record.service; then
    echo "Stop the manual Game Replay recording before upgrading." >&2
    exit 1
fi
mkdir -p "$HOME/.config/autostart" "$HOME/.local/state"
backup=$(mktemp -d "$HOME/.local/state/game-replay-backup-XXXXXX")
echo "Backup: $backup"
for file in "$HOME"/.config/game-replay{.conf,-buffer,-audio.json} "$native" "$autostart"; do
    if [[ -f $file ]]; then cp -p "$file" "$backup/"; fi
done
if ! "${cli[@]}" status >/dev/null; then
    flatpak run "$app" gsr-ui launch-daemon </dev/null >/dev/null 2>&1 &
    for i in {1..30}; do
        if "${cli[@]}" status >/dev/null; then break; fi
        sleep .3
    done
fi
"${cli[@]}" status
if [[ $# -gt 0 ]]; then
    if [[ $("${cli[@]}" recording-status) != idle ]]; then
        echo "Save any replay and stop native capture before changing settings." >&2
        exit 1
    fi
    python3 configure.py "$@"
    "${cli[@]}" reload-config
fi
if [[ -f $units/game-replay.service ]] && systemctl --user is-active --quiet game-replay.service; then
    if [[ $("${cli[@]}" recording-status) != *replay* ]]; then
        "${cli[@]}" start-replay
        sleep 1
        [[ $("${cli[@]}" recording-status) == *replay* ]] || { echo "Check native replay settings and try again." >&2; exit 1; }
    fi
fi
cat > "$autostart" <<DESKTOP
[Desktop Entry]
Type=Application
Name=GPU Screen Recorder
Icon=gpu-screen-recorder
Exec=flatpak run $app gsr-ui
Terminal=false
Hidden=false
DESKTOP
for unit in game-replay-tray game-replay-xbox; do
    if [[ -f $units/$unit.service ]]; then
        systemctl --user disable --now "$unit.service"
    fi
done
if [[ -f $units/game-replay.service ]]; then
    systemctl --user stop game-replay.service
fi
for file in "$units"/game-{record,replay,replay-tray,replay-xbox}.service "$HOME"/.local/bin/game-replay{,-audio,-run,-stop,-tray,-xbox} "$HOME"/.local/share/applications/game-replay{,-record,-screenshot}.desktop; do
    if [[ -f $file ]]; then mv "$file" "$backup/"; fi
done
systemctl --user daemon-reload
kbuildsycoca6
for component in game-replay.desktop game-replay-record.desktop game-replay-screenshot.desktop; do
    for action in _launch Save; do
        qdbus6 org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel.unregister "$component" "$action" >/dev/null 2>&1 || true
    done
done
echo "Open Alt+Z to check native hotkeys, audio and automatic replay startup."
