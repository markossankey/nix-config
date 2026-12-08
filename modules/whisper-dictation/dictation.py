import fcntl
import json
import os
from pathlib import Path
import re
import signal
import socket
import subprocess
import sys
import tempfile
import time
import wave


def notify(message, icon="1"):
    try:
        subprocess.run(
            ["hyprctl", "notify", icon, "2500", "0", message],
            stdout=subprocess.DEVNULL,
            check=True,
            timeout=3,
        )
    except (OSError, subprocess.SubprocessError) as error:
        print(f"whisper-dictation: {message} ({error})", file=sys.stderr)


def active_window():
    return json.loads(subprocess.check_output(["hyprctl", "-j", "activewindow"]))


def record(audio, control):
    with subprocess.Popen([
        "pw-record", "--rate", "16000", "--channels", "1", "--format", "s16", audio,
    ]) as recorder:
        try:
            notify("Dictation: recording. Press Super+T to stop.")
            deadline = time.monotonic() + 120
            control.settimeout(0.2)
            while time.monotonic() < deadline:
                if recorder.poll() is not None:
                    raise RuntimeError("Microphone recording ended unexpectedly.")
                try:
                    if control.recv(16) == b"stop":
                        break
                except TimeoutError:
                    pass
        finally:
            # SIGINT lets pw-record finalize the WAV header before Whisper reads it.
            recorder.send_signal(signal.SIGINT)
            try:
                recorder.wait(timeout=3)
            except subprocess.TimeoutExpired:
                recorder.kill()
                raise RuntimeError("Could not stop microphone recording cleanly.")


def dictate(control, runtime, model):
    window = active_window()
    address = window.get("address", "")
    if not re.fullmatch(r"0x[0-9a-f]+", address) or address == "0x0":
        notify("Dictation: focus a text field first.", "0")
        return

    with tempfile.TemporaryDirectory(dir=runtime) as work:
        audio = Path(work) / "input.wav"
        output = Path(work) / "transcript"
        record(audio, control)
        with wave.open(str(audio)) as wav:
            if wav.getnframes() < wav.getframerate() // 4:
                notify("Dictation: recording was too short.", "0")
                return

        notify("Dictation: transcribing…")
        subprocess.run([
            "whisper-cli", "-m", model, "-f", audio, "-l", "en", "-otxt", "-of", output,
            "-nt", "-np", "-sns",
        ], check=True, timeout=180)
        text = " ".join(output.with_suffix(".txt").read_text(encoding="utf-8").split())

    if not text:
        notify("Dictation: no speech detected.", "0")
        return

    subprocess.run(
        ["wl-copy", "--type", "text/plain;charset=utf-8"],
        input=text,
        encoding="utf-8",
        check=True,
        timeout=3,
    )
    if active_window().get("address") != address:
        notify("Dictation: focus changed. Transcript copied; paste it manually.", "0")
        return

    # Send the paste chord through a Wayland virtual keyboard without refocusing
    # the window, so the app's current text field keeps keyboard focus.
    terminal = window.get("class", "").lower() in {"kitty", "org.kde.konsole"}
    shift_down = ["-M", "shift"] if terminal else []
    shift_up = ["-m", "shift"] if terminal else []
    try:
        subprocess.run([
            "wtype", "-M", "ctrl", *shift_down, "-k", "v", *shift_up, "-m", "ctrl",
        ], check=True, timeout=3)
    except (OSError, subprocess.SubprocessError):
        notify("Dictation: auto-paste failed. Transcript copied; paste it manually.", "0")


def main(model):
    runtime_dir = os.environ.get("XDG_RUNTIME_DIR")
    if not runtime_dir:
        raise RuntimeError("XDG_RUNTIME_DIR is not set; run this in a Wayland session.")
    runtime = Path(runtime_dir) / "whisper-dictation"
    runtime.mkdir(mode=0o700, exist_ok=True)
    socket_path = runtime / "control.sock"
    with (
        (runtime / "lock").open("a") as lock,
        socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM) as control,
    ):
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            # Do not queue a second recording while Whisper is still working.
            control.setblocking(False)
            try:
                control.sendto(b"stop", str(socket_path))
            except (FileNotFoundError, ConnectionRefusedError, BlockingIOError):
                pass
            return

        socket_path.unlink(missing_ok=True)
        control.bind(str(socket_path))
        try:
            dictate(control, runtime, model)
        finally:
            socket_path.unlink(missing_ok=True)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: dictation.py <whisper-model>")
    try:
        main(sys.argv[1])
    except (OSError, ValueError, EOFError, RuntimeError, subprocess.SubprocessError, wave.Error) as error:
        print(f"whisper-dictation: {error}", file=sys.stderr)
        notify("Dictation failed. Check the Hyprland session logs.", "3")
        sys.exit(1)
