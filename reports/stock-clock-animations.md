# stock clock animations

## source and scope

the plum firmware stores compressed clock patterns under `/system/vendor/quasar/ledpatterns/clock`. the stock set identified during this session is:

- `alice_listening`
- `alice_speaking`
- `alice_thinking`
- `blink`
- `boot`
- `ringing`
- `player_next_track`
- `player_pause`
- `player_previous_track`

the original firmware `.zst` patterns were decoded into `.frames` files under `/data/clock-animations/`. optional `.loop` files contain the repeating tail. proprietary firmware binaries are not mirrored here.

## frame format

each decoded frame line contains 38 whitespace-separated values: one flag, 36 brightness values, and duration in milliseconds. the 36 brightness values map to `A0..H0`, `A1..H1`, `A2..H2`, `A3..H3`, then `DEGREE`, `DH`, `DL`, and `DM`.

## playback

use `scripts/play-clock-animation.sh`:

```sh
scripts/play-clock-animation.sh list
scripts/play-clock-animation.sh blink
scripts/play-clock-animation.sh blink 1
scripts/play-clock-animation.sh alice_listening 5
```

the optional second argument is a speed multiplier from 1 to 20. `1` uses the recorded frame duration, `3` makes playback three times slower, and `5` makes it five times slower. the default is `3`.

playback repeats until interrupted with `Ctrl+C`. when an animation has a separate `.loop` file, the player runs the initial `.frames` once and repeats the `.loop` tail; otherwise it repeats the full `.frames` file. the player restores the previous clock LED brightness values on interruption. run one player at a time. no boot hook is installed.

## observed tests

the user visually confirmed playback of `alice_thinking`, `blink`, `alice_listening`, `alice_speaking`, `ringing`, and `boot`. the three player patterns were identified in the stock set but were not individually confirmed in this session. the adjustable-speed and looping changes are implemented in the repository script; the repository copy has not been independently tested on-device.

## requirements and limits

the player expects decoded `.frames` and optional `.loop` files, plus `usleep`. pattern binaries must be supplied from the device firmware; they are not committed here. the script writes only to clock LED brightness nodes and is a playback helper, not a firmware modification.
