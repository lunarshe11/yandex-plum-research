# display and led experiments

## custom cpu temperature display

the current custom clock display replaces the normal time with the soc temperature.

- script: `/bkupgrade/data/opt/bin/cpu-clock.sh`
- startup hook: `/etc/init.d/S98cpu-clock`
- sensor: `/sys/class/thermal/thermal_zone0/temp`
- refresh interval: 0.5 seconds
- segment brightness: 65
- degree indicator: `clockDEGREE`

the script converts the sensor value from millidegrees celsius and displays a two-digit temperature. it blanks the tens digit below 10 degrees and caps the displayed value at 99. it only writes segment brightness values when they change.

the live sensor returned 43000 during the 14 december 2026 inspection. that corresponds to 43 degrees celsius at the time of capture.

## static rgb ring

the startup hook configures a static three-color pattern:

| sysfs entry | brightness |
| --- | ---: |
| `plum:red:ring1` | 255 |
| `plum:green:ring2` | 255 |
| `plum:blue:ring3` | 255 |
| the other six ring channels | 0 |

all nine ring triggers are set to `none`. this keeps the chosen colors static while the custom hook owns the ring.

## hardware interface

the kernel exposes nine ring brightness entries under `/sys/class/leds`. the clock display exposes white segment entries from `clockA0` through `clockH3` plus `clockDEGREE` and additional display segments.

## native firmware patterns

stock patterns are stored under:

- `/system/vendor/quasar/ledpatterns/oknix`
- `/system/vendor/quasar/ledpatterns/clock`

the `oknix` directory contains readable patterns for listening, speaking, thinking, bluetooth, calls, timers, volume, and other states. the clock directory contains compressed patterns for listening, speaking, thinking, boot, ringing, battery, and playback states.

the firmware provides `led_util`, `clock_led_util`, and `frame_buffer_ledpattern_analyser` as links to `maind`.

## interaction with stock firmware

the native `led_ring_fb` trigger hands ring control to the stock firmware. the custom startup hook changes all nine ring triggers to `none`. stock ring animations may therefore be hidden while the custom static mode is active.

the custom clock script also writes to the same segment leds used by the stock time display and clock animations.

## observed limitation

the user previously reported a short blank interval on the display. the exact cause has not been measured. the current script uses a 0.5 second update interval and skips unchanged segment writes. do not attribute any remaining blanking to a specific driver without a fresh trace.

## related report

see [custom display and rgb ring](custom-display-and-rgb-ring.md) for the full script behavior and boot integration.
