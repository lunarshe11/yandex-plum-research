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

the repository documents the format and player, but does not mirror proprietary firmware binaries. copy each corresponding `.zst` file into `/data/clock-animations/patterns/` on the device.

## frame format

each decompressed frame is 39 bytes: one flag byte, 36 brightness bytes, and a two-byte big-endian duration in milliseconds. the 36 values map to `A0..H0`, `A1..H1`, `A2..H2`, `A3..H3`, then `DEGREE`, `DH`, `DL`, and `DM`.

## playback

use `scripts/play-clock-animation.sh`:

```sh
scripts/play-clock-animation.sh list
scripts/play-clock-animation.sh blink
scripts/play-clock-animation.sh alice_listening
```

the player writes only to clock LED brightness nodes and restores the previous values when interrupted. run one player at a time. no boot hook is installed.

## observed tests

the user visually confirmed playback of `alice_thinking`, `blink`, `alice_listening`, `alice_speaking`, `ringing`, and `boot`. the three player patterns were identified in the stock set but were not individually confirmed in this session.

## requirements and limits

the helper requires `zstd`, `od`, and `usleep`. pattern binaries must be supplied from the device firmware; they are not committed here. the script is a playback helper, not a firmware modification.
