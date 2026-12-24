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

Clips and recordings default to ~/Videos/Replays. Applying buffer changes clears unsaved footage. Stop a manual recording before changing its output folder.
