# Game Replay for KDE Plasma 6

A tray menu and KDialog controls for GPU Screen Recorder on Wayland. The replay buffer starts at login. Manual recording runs a second hardware encoder while active.

## Install

Requires GPU Screen Recorder (Flatpak com.dec05eba.gpu_screen_recorder), systemd user services, Plasma 6, KDialog, Spectacle, Python 3 with PyQt6, xdg-user-dirs and notify-send.

Run `./install.sh DP-1` with your monitor connector from `kscreen-doctor -o`. This installs user services and launches desktop capture with desktop audio immediately. Defaults are AV1, 60 fps and 60 seconds in RAM. Choose encoder, duration and output folder in Game Replay. Existing settings in ~/.config/game-replay.conf and ~/.config/game-replay-buffer take precedence.

| Shortcut | Action |
| --- | --- |
| Alt + ] | Toggle recording |
| Alt + [ | Capture current monitor to Pictures/Screenshots |
| Alt + backslash | Save replay |
| Xbox Share | Save replay |

Clips and recordings default to ~/Videos/Replays. Applying buffer changes clears unsaved footage. Stop a manual recording before changing its output folder.

## Xbox Share button

Run `./install.sh DP-1` with your own connector name to install or upgrade. The installer enables `game-replay-xbox.service` at login and starts it immediately. Press Share once while the buffer is running to save a clip in the configured replay folder. The listener checks for newly connected controllers every three seconds.

Tested over Bluetooth with an Xbox Wireless Controller. The listener requires read access to a Microsoft Xbox input device (vendor ID `045e`) that sends Linux `KEY_RECORD` (167). Other drivers or third-party controllers may report a different button code.

Run `journalctl --user -fu game-replay-xbox.service` to check for “Listening on” when connected and “Share pressed” when pressed. If a press registers without a clip, check `systemctl --user status game-replay.service`.

To disable controller support, run `systemctl --user disable --now game-replay-xbox.service`. Keyboard shortcuts continue to work.
