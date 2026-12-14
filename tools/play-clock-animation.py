#!/usr/bin/env python3
"""Play a stock Plum clock animation on a device over SSH.

Run this on the host that has zstd and the downloaded .binscled.zst patterns.
"""
from __future__ import annotations

import argparse
import pathlib
import shlex
import subprocess
import sys

ANIMATIONS = (
    "alice_listening", "alice_speaking", "alice_thinking", "blink", "boot",
    "ringing", "player_next_track", "player_pause", "player_previous_track",
)
LED_NAMES = [f"{segment}{digit}" for digit in range(4) for segment in "ABCDEFGH"]
LED_NAMES += ["DEGREE", "DH", "DL", "DM"]
FRAME_SIZE = 39


def decode(path: pathlib.Path) -> list[tuple[list[int], int, int]]:
    raw = subprocess.check_output(["zstd", "-q", "-d", "-c", str(path)])
    if len(raw) % FRAME_SIZE:
        raise ValueError(f"{path}: decompressed size {len(raw)} is not divisible by {FRAME_SIZE}")
    frames = []
    for pos in range(0, len(raw), FRAME_SIZE):
        frame = raw[pos:pos + FRAME_SIZE]
        values = list(frame[1:37])
        duration_ms = int.from_bytes(frame[37:39], "big")
        frames.append((values, duration_ms, frame[0]))
    if not frames:
        raise ValueError(f"{path}: no frames found")
    return frames


def make_remote_script(frames, duration: float) -> str:
    lines = [
        "set -eu",
        "L=/sys/class/leds/plum:white:clock",
        "SNAP=/tmp/plum-clock-animation.$$.snapshot",
        "for n in " + " ".join(LED_NAMES) + "; do",
        '  test -r "$L$n/brightness" || { echo "missing LED: $L$n" >&2; exit 1; }',
        '  printf "%s %s\\n" "$n" "$(cat "$L$n/brightness")" >> "$SNAP"',
        "done",
        "restore() { while read n v; do echo "$v" > "$L$n/brightness"; done < "$SNAP"; rm -f "$SNAP"; }",
        "trap restore EXIT HUP INT TERM",
        "end=$(( $(date +%s) + " + str(max(1, int(duration))) + " ))",
        "while [ \"$(date +%s)\" -lt \"$end\" ]; do",
    ]
    for values, duration_ms, _flag in frames:
        for name, value in zip(LED_NAMES, values):
            lines.append(f'  echo {value} > "$L{name}/brightness"')
        if duration_ms:
            lines.append(f"  usleep {duration_ms * 1000}")
    lines += ["done", "restore", "trap - EXIT HUP INT TERM"]
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("animation", choices=ANIMATIONS + ("list",))
    parser.add_argument("--patterns-dir", type=pathlib.Path, default=pathlib.Path("patterns"))
    parser.add_argument("--host", default="192.168.1.111")
    parser.add_argument("--port", type=int, default=2222)
    parser.add_argument("--user", default="root")
    parser.add_argument("--duration", type=float, default=4.0, help="playback duration in seconds")
    args = parser.parse_args()

    if args.animation == "list":
        print("\n".join(ANIMATIONS))
        return 0
    if args.duration <= 0:
        parser.error("--duration must be greater than zero")

    pattern = args.patterns_dir / f"{args.animation}.zst"
    if not pattern.is_file():
        print(f"pattern not found: {pattern}", file=sys.stderr)
        return 2

    try:
        frames = decode(pattern)
        remote = make_remote_script(frames, args.duration)
        target = f"{args.user}@{args.host}"
        command = [
            "ssh", "-p", str(args.port), "-o", "BatchMode=yes",
            "-o", "ConnectTimeout=5", target, "sh", "-s",
        ]
        result = subprocess.run(command, input=remote, text=True, check=False)
        return result.returncode
    except (OSError, subprocess.CalledProcessError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
