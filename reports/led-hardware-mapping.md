# led hardware mapping

this report maps the visible ring and clock leds to their actual i2c controller devices. observations were collected from the live device tree and sysfs on 14 december 2026. no i2c registers were read or written.

## overview

| component | controller | i2c address | live device tree node | mapped outputs |
| --- | --- | --- | --- | ---: |
| rgb ring | AW9110 | `0x5b` on bus 1 | `aw9110_led@5b` | 9 |
| white clock display | IS31FL3236 | `0x3f` on bus 0 | `led-controller@3f` | 36 |

the split is confirmed by the resolved `device` symlink of each Linux LED class entry and by matching labels in the live device tree.

## ring: AW9110

device tree compatible:

`awinic,aw9110`

device tree node:

`/sys/firmware/devicetree/base/soc/aobus@ff800000/i2c@5000/aw9110_led@5b`

the node defines nine LED children:

| child | sysfs label |
| --- | --- |
| `led1_r` | `plum:red:ring1` |
| `led1_g` | `plum:green:ring1` |
| `led1_b` | `plum:blue:ring1` |
| `led2_r` | `plum:red:ring2` |
| `led2_g` | `plum:green:ring2` |
| `led2_b` | `plum:blue:ring2` |
| `led3_r` | `plum:red:ring3` |
| `led3_g` | `plum:green:ring3` |
| `led3_b` | `plum:blue:ring3` |

all nine sysfs entries resolve to the same I2C device at `1-005b`. each ring zone has separate red, green, and blue brightness controls.

the AW9110 datasheet describes a 10-output controller that can operate as GPIO or constant-current LED outputs, with 256 brightness steps and hardware blink / fade modes. the live plum device tree exposes nine LED outputs. the tenth output is not represented by a ring LED child in this device tree snapshot. its board-level use is unknown.

the device tree sets `led_ring_fb` as the default trigger for all nine ring channels. the custom `S98cpu-clock` hook changes these triggers to `none` and sets ring 1 red, ring 2 green, and ring 3 blue to brightness 255. this explains why the custom static ring takes ownership away from stock Quasar ring animations.

## clock: IS31FL3236

device tree compatible:

`issi,is31fl3236`

device tree node:

`/sys/firmware/devicetree/base/soc/cbus@ffd00000/i2c@1d000/led-controller@3f`

the node has exactly 36 LED children. all 36 clock sysfs entries resolve to the I2C device at `0-003f`.

the device tree labels map the chip outputs to the clock display:

| output range | labels |
| --- | --- |
| 1 to 16 | digit segments across positions 0 and 1 |
| 17 to 19 | `clockDH`, `clockDM`, `clockDL` |
| 20 to 35 | digit segments across positions 2 and 3 |
| 36 | `clockDEGREE` |

the labels include the A through H segment groups at positions 0 to 3, plus degree, hour, minute, and additional display indicators. the exact physical segment geometry is defined by the board layout; the kernel labels provide the logical mapping.

the IS31FL3236 is a 36-channel PWM LED driver. the clock consumes all 36 device-tree child entries in this build. the driver binding and kernel driver support the 36 independent current sinks.

## userspace and firmware ownership

the LED class is exported at `/sys/class/leds`. Quasar also ships:

- `/system/vendor/quasar/led_util`
- `/system/vendor/quasar/clock_led_util`
- `/system/vendor/quasar/frame_buffer_ledpattern_analyser`
- readable ring patterns under `/system/vendor/quasar/ledpatterns/oknix`
- compressed clock patterns under `/system/vendor/quasar/ledpatterns/clock`

the three utilities are links to `maind`, so they are not independent binaries.

the hackalice.me LED reference says Plum / Lite 2 uses three RGB ring zones through sysfs with the stock `led_ring_fb` trigger. this matches the live sysfs labels and device-tree map. the recipe's six-zone SN3236 details apply to the first-generation Mini and should not be copied onto this Plum ring.

## custom configuration

the current custom ring is configured by:

- `/etc/init.d/S98cpu-clock`
- `/bkupgrade/data/opt/bin/cpu-clock.sh`

the clock script uses the IS31FL3236-backed clock segment entries to show CPU temperature. the init hook uses the AW9110-backed ring entries for the static three-color pattern.

## references

- [hackalice.me LED recipe](https://hackalice.me/recipes/led/)
- [IS31FL3236 kernel driver](https://github.com/torvalds/linux/blob/master/drivers/leds/leds-is31fl32xx.c)
- [IS31FL3236 driver overview](https://docs.qmk.fm/drivers/is31fl3236)
- [AW9110 datasheet](https://www.cecb2b.com/batchupload/inventoryother/zfa_ic_inventory/201143/zfa__332286_020c734533c8b52bf5201c67c3f68906.PDF)

## open items

- identify whether the unused tenth AW9110 output is wired elsewhere or left unconnected.
- inspect the framebuffer and Quasar animation ownership path without interrupting normal Alice behavior.
- document logical-to-physical ring orientation only if it can be verified without guessing.
