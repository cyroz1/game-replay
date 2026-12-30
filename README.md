# Game Replay for KDE Plasma 6

GPU Screen Recorder owns the overlay, tray, replay buffer, manual recording, audio and global hotkeys. This repository sets up login startup and migrates earlier Game Replay installations. After setup, use **Alt+Z** or the GPU Screen Recorder tray icon to change settings.

## Install

Use your regular account in a Plasma 6 session with systemd user services. Install the GPU Screen Recorder Flatpak and open its native UI once. Save your monitor and capture settings, then close the overlay.

```sh
flatpak install flathub com.dec05eba.gpu_screen_recorder
flatpak run com.dec05eba.gpu_screen_recorder gsr-ui launch-show
```

From the repository directory run `./install.sh` to launch the native UI in the background and enable it at login. By default the installer preserves native settings and shortcuts. In **Replay**, choose automatic startup at system startup if you want a running buffer at login. Launching the UI alone does not enable replay.

### Optional native shortcuts

Run `./install.sh --hotkeys` to enable native keyboard and gamepad hotkeys and set the following bindings. This option requires Python 3 and native config version 3. Save any wanted replay first and stop native capture before applying options.

| Action | Keyboard | Xbox controller |
| --- | --- | --- |
| Save replay | Alt + backslash | Hold Share |
| Screenshot | Alt + [ | Tap Share |
| Toggle recording | Alt + ] | Guide + D-pad Left |

Change these in the native hotkey settings. The native controller bindings support presses and holds. Double-tapping Share can take two screenshots. The previous custom sound cues and input listener have been retired. Use GPU Screen Recorder's notification settings for feedback.

## Upgrade from Game Replay

Save unsaved footage and stop manual recording first. The installer prints a backup directory under `~/.local/state/` containing the old scripts, units, launchers and available settings. It removes the old tray, capture services, KDE shortcuts and Xbox helper. Existing clips stay in place. When the old buffer is active the installer checks for a running native replay before stopping the old one.

To transfer the old capture preferences and apply the shortcuts above, run:

```sh
./install.sh --import-legacy --hotkeys
```

The flags work independently. Import reads `~/.config/game-replay.conf`, `~/.config/game-replay-buffer` and optionally `~/.config/game-replay-audio.json`. It sets the codec, quality, frame rate, replay duration, save folder and audio tracks for the applicable modes. Importing a previously enabled microphone enables mic capture. Replay uses RAM, starts at login and stays active during manual recording. Choose your monitor in the native UI. Check capture levels in KDE's audio mixer while recording.

## Audio and verification

In **Alt+Z**, check both **Replay** and **Record**. Put desktop and microphone on the same audio track to hear both together, or add a second track for independent editing. Most players play one track at a time. Adjust the recorder's input streams in the audio mixer to change the balance.

Check capture state with `flatpak run --command=gsr-ui-cli com.dec05eba.gpu_screen_recorder recording-status`. Expect `replay` while buffering and `replay record` while both run. If Share does nothing, check controller access in the Flatpak and try binding Share directly in the native overlay. To restore prior settings, close GPU Screen Recorder and copy the backed-up `config_ui` to `~/.var/app/com.dec05eba.gpu_screen_recorder/config/gpu-screen-recorder/`.
