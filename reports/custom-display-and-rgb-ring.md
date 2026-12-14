# custom display and ring

custom changes verified on the running yandex plum evt2 on 14 december 2026.

## cpu temperature on the clock display

the custom script replaces the normal clock display with the current soc temperature.

| item | value |
| --- | --- |
| script | `/bkupgrade/data/opt/bin/cpu-clock.sh` |
| startup hook | `/etc/init.d/S98cpu-clock` |
| sensor | `/sys/class/thermal/thermal_zone0/temp` |
| sensor unit | millidegrees celsius |
| display update interval | 0.5 seconds |
| segment brightness | 65 |
| displayed range | 0 to 99 degrees |
| degree marker | `clockDEGREE` |

the script reads the thermal sensor, divides the value by 1000, and displays a two-digit number using the clock segment leds. the tens digit is blank for temperatures below 10. the degree indicator is illuminated beside the digits.

the script checks the current brightness before writing a segment. unchanged values are left alone to reduce unnecessary sysfs writes and visible flicker.

the script runs in the background. the init hook stores its pid in `/run/cpu-clock.pid` and redirects script output to `/tmp/cpu-clock.log`.

the live sensor returned `43000`, corresponding to 43 degrees celsius, during the verification session.

## static rgb ring

the same startup hook configures a static three-color ring using the kernel led class.

| led entry | color | brightness |
| --- | --- | ---: |
| `plum:red:ring1` | red | 255 |
| `plum:green:ring2` | green | 255 |
| `plum:blue:ring3` | blue | 255 |
| other six ring entries | off | 0 |

all nine ring triggers are set to `none`. this gives the custom script direct control of the three selected channels and prevents the kernel's `led_ring_fb` trigger from changing them.

the live sysfs values matched this configuration at the time of inspection. the user also confirmed that the clock temperature and colored ring were working after a reboot.

## boot integration

`S98cpu-clock` has `start`, `stop`, and `restart` actions. on start, it sets the ring, launches the display script, and writes the child process id to the pid file. on stop, it sends a signal to that process and removes the pid file.

the hook is under `/etc/init.d`, which is part of the read-only root filesystem after normal boot. it was created while the root filesystem was mounted read-write. the executable script itself is stored under `/bkupgrade/data`, which remains on the read-write upgrade partition.

## interaction with stock firmware

the firmware contains native ring animations under `/system/vendor/quasar/ledpatterns/oknix` and compressed clock animations under `/system/vendor/quasar/ledpatterns/clock`.

the custom ring deliberately sets all nine triggers to `none`, so stock ring animations may not display while this custom mode owns the ring. restoring the native `led_ring_fb` trigger would return ring control to the stock animation path. the custom clock script also writes to the same clock segment leds that the firmware uses for time and animation states.

## files

- `/bkupgrade/data/opt/bin/cpu-clock.sh`
- `/etc/init.d/S98cpu-clock`
- `/tmp/cpu-clock.log`
- `/run/cpu-clock.pid`

no firmware binaries were modified for these customizations.
