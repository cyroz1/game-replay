# Game Replay for KDE Plasma 6

A tray menu and KDialog controls for GPU Screen Recorder on Wayland. The replay buffer starts at login. Manual recording runs a second hardware encoder while active.

## Install or upgrade

Requires GPU Screen Recorder (Flatpak com.dec05eba.gpu_screen_recorder), systemd user services, Plasma 6, KDialog, Spectacle, Python 3 with PyQt6, xdg-user-dirs and notify-send.

For Xbox audio feedback, install KDE Ocean sounds and either `paplay` or `pw-play`. The installer warns about missing audio dependencies and continues with gesture support.

Run `./install.sh DP-1` with your monitor connector from `kscreen-doctor -o`. This installs user services and launches desktop capture with desktop audio immediately. Defaults are AV1, 60 fps and 60 seconds in RAM. Choose encoder, duration and output folder in Game Replay. Existing settings in ~/.config/game-replay.conf and ~/.config/game-replay-buffer take precedence.

| Shortcut | Action |
| --- | --- |
| Alt + ] | Toggle recording |
| Alt + [ | Capture current monitor to Pictures/Screenshots |
| Alt + backslash | Save replay |
| Xbox Share tap | Screenshot |
| Xbox Share hold (600 ms) | Save replay |
| Xbox Share double tap (350 ms window) | Toggle recording |

Clips and recordings default to ~/Videos/Replays. Applying buffer changes clears unsaved footage. Stop a manual recording before changing its output folder.

## Xbox Share button

For Xbox audio feedback, install KDE Ocean sounds and either `paplay` or `pw-play`. The installer warns about missing audio dependencies and continues with gesture support.

The installer enables `game-replay-xbox.service` at login and restarts it immediately so upgrades take effect. Disable any other Share helper to avoid duplicate actions.

Release Share and wait 350 ms for a screenshot. A second press within that window toggles recording and cancels the screenshot. Holding Share for 600 ms saves one replay, even if you keep holding it.

| Result | KDE Ocean sound |
| --- | --- |
| Screenshot created | `completion-success` |
| Replay created | `outcome-success` |
| Recording started | `device-added` |
| Recording stopped | `device-removed` |
| No new file detected within five seconds or recording state unchanged | `dialog-error` |

The listener reads sound files from `/usr/share/sounds/ocean/stereo/` and plays them on the default audio output. The listener checks for newly connected controllers every three seconds.

Tested over Bluetooth with an Xbox Wireless Controller. The listener requires read access to a Microsoft Xbox input device (vendor ID `045e`) that sends Linux `KEY_RECORD` (167). Other drivers or third-party controllers may report a different button code.

Run `journalctl --user -fu game-replay-xbox.service` to check for “Listening on” when connected and “Xbox Share:” when pressed. If a press registers without a clip, check `systemctl --user status game-replay.service`.

To disable controller support, run `systemctl --user disable --now game-replay-xbox.service`. Keyboard shortcuts continue to work.
