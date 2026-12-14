# stock clock animations

## summary

the Plum firmware ships compressed clock-display patterns. the nine patterns below were decoded and played on the device; playback was observed to work. this report documents the tested set and a host-side player.

| pattern | purpose |
| --- | --- |
| `alice_listening` | listening state |
| `alice_speaking` | speaking state |
| `alice_thinking` | thinking state |
| `blink` | short blink |
| `boot` | startup animation |
| `ringing` | incoming-call/ringing animation |
| `player_next_track` | next-track transition |
| `player_pause` | playback paused |
| `player_previous_track` | previous-track transition |

## pattern format

the source files use the `.binscled.zst` format and are zstd-compressed. after decompression, the stream is a sequence of fixed 39-byte frames:

| offset | size | meaning |
| ---: | ---: | --- |
| 0 | 1 byte | frame flags |
| 1 | 36 bytes | brightness values for the display channels |
| 37 | 2 bytes | frame duration in milliseconds, unsigned big-endian |

the 36 channel values map to 32 seven-segment positions (A-H across four digits) plus the degree indicator and three auxiliary display channels. the player maps these to `clockA0` through `clockH3`, `clockDEGREE`, `clockDH`, `clockDL`, and `clockDM`.

## player

`tools/play-clock-animation.py` runs on a Linux host with Python 3, the `zstd` command, and SSH access to the Plum device. The compressed pattern files must be placed in a local `patterns/` directory using the names in the table above, with a `.zst` suffix.

examples:

```sh
python3 tools/play-clock-animation.py list
python3 tools/play-clock-animation.py blink
python3 tools/play-clock-animation.py alice_speaking --duration 6
python3 tools/play-clock-animation.py ringing --host 192.168.1.111 --port 2222 --user root
```

the default target is `root@192.168.1.111:2222`. override it with `--host`, `--port`, and `--user`. SSH must use key-based or otherwise non-interactive authentication because the player enables `BatchMode=yes`.

the player snapshots the current brightness of every clock channel, plays frames for the requested duration, and restores the snapshot on normal exit or a handled signal. It does not install a service, change startup configuration, or alter the ring LEDs. Avoid running it at the same time as another process that writes to the clock display; concurrent writers can overwrite each other's output.

## source and attribution

the decoder and playback behavior were studied from [dimap/yapanel-web](https://github.com/dimap/yapanel-web), particularly `server.py` functions `decode_clock_pattern` and `clock_player_script`. This repository contains the independently written host-side player, not the upstream project or firmware pattern binaries.

the stock compressed pattern files are not committed here. They are firmware assets; copy only files you are authorized to use from the device or a firmware image.

## verification notes

all nine listed animations were played on a Plum device during the 14 december 2026 session. the playback tests restored the prior display brightness after each run. the script is documented as a host-side utility and has not been installed as an init service on the device.
