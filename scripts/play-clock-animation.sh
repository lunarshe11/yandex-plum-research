#!/bin/sh
# Play decoded stock Plum clock frames with adjustable speed.
# Each frame line contains a flag, 36 brightness values, and duration in ms.
# Optional .loop contains the repeating tail after the initial frames.

DIR=${DIR:-/data/clock-animations}
BASE=${BASE:-/sys/class/leds/plum:white:clock}
SNAP=${SNAP:-/tmp/plum-clock-animation.snap}
LEDS="A0 B0 C0 D0 E0 F0 G0 H0 A1 B1 C1 D1 E1 F1 G1 H1 A2 B2 C2 D2 E2 F2 G2 H2 A3 B3 C3 D3 E3 F3 G3 H3 DEGREE DH DL DM"

usage() {
    echo "usage: $0 {list|ANIMATION} [speed]"
    echo "speed: integer 1-20; 1=original, 3=three times slower (default), 5=five times slower"
    exit 2
}

restore() {
    if [ -f "$SNAP" ]; then
        while read n v; do
            echo "$v" > "$BASE$n/brightness" 2>/dev/null
        done < "$SNAP"
        rm -f "$SNAP"
    fi
}

play_stream() {
    while IFS= read -r line; do
        set -- $line
        [ "$#" -eq 38 ] || continue
        shift
        duration=${37}
        i=1
        for n in $LEDS; do
            eval "value=\$$i"
            echo "$value" > "$BASE$n/brightness" || return 1
            i=$((i + 1))
        done
        usleep $((duration * speed * 1000))
    done
}

[ "$#" -ge 1 ] || usage
if [ "$1" = list ]; then
    for f in "$DIR"/*.frames; do
        [ -f "$f" ] && basename "$f" .frames
    done
    exit 0
fi

name=$1
speed=${2:-3}
case "$speed" in ''|*[!0-9]*) echo "speed must be an integer from 1 to 20" >&2; exit 2;; esac
[ "$speed" -ge 1 ] && [ "$speed" -le 20 ] || { echo "speed must be from 1 to 20" >&2; exit 2; }
[ -f "$DIR/$name.frames" ] || { echo "animation not found: $name" >&2; usage; }
[ -w "$BASE"A0/brightness ] || { echo "clock LED sysfs entries not found: $BASE" >&2; exit 1; }

for n in $LEDS; do
    echo "$n $(cat "$BASE$n/brightness")"
done > "$SNAP" || exit 1

trap 'restore; exit 0' INT TERM HUP
trap restore EXIT

if [ -f "$DIR/$name.loop" ]; then
    play_stream < "$DIR/$name.frames" || exit 1
    while :; do
        play_stream < "$DIR/$name.loop" || exit 1
    done
else
    while :; do
        play_stream < "$DIR/$name.frames" || exit 1
    done
fi
