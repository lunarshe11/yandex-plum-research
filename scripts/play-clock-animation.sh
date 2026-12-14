#!/bin/sh
# Play a stock Plum clock animation from a local .zst pattern.
# Requires zstd, od, and usleep.

set -eu

PATTERN_DIR=${PATTERN_DIR:-/data/clock-animations/patterns}
LED_ROOT=${LED_ROOT:-/sys/class/leds/plum:white:clock}
STATE_FILE=${STATE_FILE:-/tmp/plum-clock-animation.$$.state}
PATTERNS="alice_listening alice_speaking alice_thinking blink boot ringing player_next_track player_pause player_previous_track"
LEDS="A0 B0 C0 D0 E0 F0 G0 H0 A1 B1 C1 D1 E1 F1 G1 H1 A2 B2 C2 D2 E2 F2 G2 H2 A3 B3 C3 D3 E3 F3 G3 H3 DEGREE DH DL DM"

usage() {
    echo "usage: $0 {list|PATTERN}"
    exit 2
}

if [ "${1:-}" = list ]; then
    printf '%s\n' $PATTERNS
    exit 0
fi
[ "$#" -eq 1 ] || usage
name=$1
case " $PATTERNS " in *" $name "*) ;; *) usage ;; esac

for cmd in zstd od usleep; do
    command -v "$cmd" >/dev/null 2>&1 || { echo "missing dependency: $cmd" >&2; exit 1; }
done

pattern="$PATTERN_DIR/$name.zst"
[ -r "$pattern" ] || { echo "pattern not found: $pattern" >&2; exit 1; }

for led in $LEDS; do
    node="$LED_ROOT$led/brightness"
    [ -r "$node" ] && [ -w "$node" ] || { echo "clock LED unavailable: $node" >&2; exit 1; }
done

restore() {
    if [ -f "$STATE_FILE" ]; then
        while read led value; do
            echo "$value" > "$LED_ROOT$led/brightness" 2>/dev/null || :
        done < "$STATE_FILE"
        rm -f "$STATE_FILE"
    fi
}
trap 'restore; exit 0' INT TERM HUP
trap restore EXIT

for led in $LEDS; do
    printf '%s %s\n' "$led" "$(cat "$LED_ROOT$led/brightness")" >> "$STATE_FILE"
done

set -- $(zstd -q -d -c "$pattern" | od -An -v -tu1)
[ "$#" -gt 0 ] || { echo "empty pattern" >&2; exit 1; }

loop_data=
play_frames() {
    while [ "$#" -ge 39 ]; do
        flag=$1
        shift
        for led in $LEDS; do
            echo "$1" > "$LED_ROOT$led/brightness"
            shift
        done
        hi=$1
        lo=$2
        shift 2
        if [ "$flag" -ne 0 ] && [ -z "$loop_data" ]; then
            loop_data="$*"
        fi
        usleep $(( (hi * 256 + lo) * 1000 ))
    done
    [ "$#" -eq 0 ] || { echo "invalid frame length" >&2; return 1; }
}

play_frames "$@"
if [ -n "$loop_data" ]; then
    while :; do
        # The flagged frame marks the start of the repeating tail.
        # Save/restore is handled by the signal and exit traps above.
        set -- $loop_data
        play_frames "$@"
    done
fi
