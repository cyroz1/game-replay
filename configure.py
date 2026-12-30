#!/usr/bin/python3
import json
import sys
import tempfile
from pathlib import Path

home = Path.home()
legacy = home / ".config"
native = home / ".var/app/com.dec05eba.gpu_screen_recorder/config/gpu-screen-recorder/config_ui"
if not native.exists():
    raise SystemExit("Open GPU Screen Recorder once and save its settings before importing.")
data = json.loads(native.read_text())
if data["main"]["config_file_version"] != 3:
    raise SystemExit("Unsupported native configuration version. Use the UI to transfer settings.")
if "--import-legacy" in sys.argv:
    video = dict(line.split("=", 1) for line in (legacy / "game-replay.conf").read_text().splitlines() if "=" in line)
    duration, folder = (legacy / "game-replay-buffer").read_text().splitlines()
    audio_file = legacy / "game-replay-audio.json"
    audio = json.loads(audio_file.read_text()) if audio_file.exists() else {}
    tracks = [["device:default_output"]]
    if audio.get("enabled"):
        mic = "device:" + audio["source"]
        if audio.get("separate"):
            tracks.append([mic])
        else:
            tracks[0].append(mic)
    for key in ("record", "replay"):
        section = data[key]
        section.update(save_directory=folder, organize_into_folders="no", container="mp4")
        section["record_options"].update(
            advanced_view=True, codec=video["CODEC"], fps=int(video["FPS"]),
            video_quality=video["QUALITY"], framerate_mode="vfr",
            low_power_mode=False,
            audio_track_item=[dict(application_audio_invert=False, audio_inputs=inputs, name="") for inputs in tracks])
    data["replay"].update(time=int(duration), replay_storage="ram", suspend_replay_while_recording=False,
                          turn_on_replay_automatically_mode="turn_on_at_system_startup")
    data["screenshot"]["save_directory"] = str(home / "Pictures/Screenshots")

if "--hotkeys" in sys.argv:
    # MGL backslash, right bracket and left bracket with left Alt.
    data["replay"]["save_hotkey"] = dict(key=54, modifiers=16)
    data["record"]["start_stop_hotkey"] = dict(key=48, modifiers=16)
    data["screenshot"]["take_screenshot_hotkey"] = dict(key=47, modifiers=16)
    data["main"].update(hotkeys_enable_option="enable_hotkeys",
                        joystick_hotkeys_enable_option="enable_hotkeys",
                        joystick_take_screenshot_hotkey=dict(buttons="share", hold=False),
                        joystick_save_replay_hotkey=dict(buttons="share", hold=True),
                        joystick_toggle_record_hotkey=dict(buttons="guide+dpad_left", hold=False))

with tempfile.NamedTemporaryFile(mode="w", dir=native.parent, delete=False) as output:
    temporary = Path(output.name)
    json.dump(data, output, indent=2)
    output.write("\n")
temporary.replace(native)
