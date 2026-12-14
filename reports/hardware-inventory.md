# hardware inventory

live hardware inventory collected from the running yandex plum evt2 on 14 december 2026. device identity and driver bindings were read from sysfs and the live device tree. no i2c register writes or gpio changes were performed.

## device tree

the live device tree reports:

- `yandex,plum-evt2`
- `yandex,plum`
- `amlogic, axg`

the model is therefore identified by the running kernel as plum evt2 on the amlogic axg platform.

## i2c devices

the following devices were present under `/sys/bus/i2c/devices` and had matching kernel drivers.

| bus address | sysfs device name | bound driver | observed role |
| --- | --- | --- | --- |
| `0-003f` | `is31fl3236` | `is31fl32xx` | 36-channel clock LED driver |
| `0-0050` | `24c02` | `at24` | eeprom |
| `1-0012` | `aw933xx_aw9610x` | `aw933xx_aw9610x` | AW96103 capacitive touch / proximity sensor |
| `1-0050` | `24c02` | `at24` | eeprom |
| `1-0053` | `ltr308als01` | `ltr308als01` | ambient light sensor |
| `1-005b` | `aw9110` | `aw9110` | nine-channel RGB ring controller |
| `1-0068` | `fs2105` | `fs2105` | audio amplifier |

the LED mapping is now confirmed through resolved sysfs parent links and device-tree labels:

- all nine `plum:*:ring*` entries belong to the AW9110 at `1-005b`.
- all 36 `plum:white:clock*` entries belong to the IS31FL3236 at `0-003f`.
- the AW9110 device tree maps three RGB zones as `led1_r/g/b`, `led2_r/g/b`, and `led3_r/g/b`.
- the IS31FL3236 device tree has 36 children labelled for the clock segments and indicators.

the two eeprom entries were only identified by their kernel name. their contents were not read.

## input devices

the kernel exposed three input devices:

| input name | handler | observed description |
| --- | --- | --- |
| `input_btrcu` | `event0` | button / remote-control input |
| `gpio-keys` | `event1` | gpio-backed physical keys |
| `aw9610x` | `event2` | capacitive sensor input |

the AW9610x driver's `chip_info` file reported chip id `0xa9610b00` and `chip_name: AW96103`. its operation mode was reported as active. the input capabilities were inspected through `/proc/bus/input/devices`. no raw key or touch events were recorded.

## ambient light sensor

the IIO device is named `ltr308als01`. its live interface provides intensity raw/input readings, scale, offset, gain, integration time, and sampling frequency.

at the time of capture:

- integration time: 0.4 seconds
- sampling frequency: 40 hz
- scale: 0.080645
- raw reading: 0

the raw reading is a momentary sample, not a sensor health verdict. the boot service `S80light-sensor` selects configuration values from `/etc/light-sensor.conf` and applies calibration data from the unifykeys interface.

## cpu frequency and thermal management

cpu0 reports the `interactive` governor. available frequencies are:

- 100 mhz
- 250 mhz
- 500 mhz
- 667 mhz
- 1000 mhz
- 1200 mhz

the maximum reported frequency is 1200 mhz. the live thermal zone is `soc_thermal`, with policy `power_allocator`. its temperature reading was 43000 millidegrees celsius during the capture.

## loaded kernel modules and wireless hardware

the modules relevant to the inspected subsystems included:

- `sdio_bt`
- `vlsicomm`
- `aml_sdio`
- `aml_info`
- `ltr308als01`
- `leds_is31fl32xx`
- `snd_soc_fs2105`
- `key_aw933xx`
- `optee_armtz`
- `optee`

the live Wi-Fi device tree compatible is `amlogic, aml_wifi`. the seven enumerated SDIO functions report vendor and device values `0x8888:0x8888` and bind to `aml_w1_sdio`. the helper `yandex-wifichipmodel` reports `Amlogic`. the Bluetooth startup script uses the Amlogic attach branch on `ttyS1`, and the W1 Bluetooth firmware files are present.

these observations strongly support an Amlogic W1-family combo radio. public third-party driver notes associate SDIO ID `0x8888:0x8888` with W155S1 / W155S2 devices. the exact W1 silicon variant and module manufacturer remain unconfirmed because the local device tree does not report a specific part number.

the hackalice.me Plum profile currently describes a Unisoc radio. that description conflicts with this unit's local device tree and driver stack. see [wireless hardware identification](wireless-hardware.md) for the evidence and caveats.

## startup services tied to hardware

the following stock init scripts were inspected:

| script | function |
| --- | --- |
| `S38touch-settings` | selects the plum or prune AW933xx firmware configuration |
| `S45amplifier-settings` | detects the active amplifier and loads its model-specific settings |
| `S47alsa-audio-monitor` | starts the ALSA diagnostics monitor with the plum profile |
| `S55ble` | applies the configured Bluetooth LE connection interval |
| `S61leds_brightness` | applies per-color clock brightness correction |
| `S80light-sensor` | configures and calibrates the IIO light sensor |
| `S89color-matrix` | loads the color correction matrix for the LED framebuffer |
| `S90config-framebuffer` | sets boot-logo framebuffer brightness and pattern |

the amplifier startup service detects the chip by its I2C sysfs name. it selected the `fs2105` settings family on this unit.

## private runtime data

Quasar stores operational state under `/data/quasar/data`. a filename-only inventory showed stores for Bluetooth known devices, phone-call accounts, Wi-Fi, user configuration, Matter devices, local events, capabilities, IoT scenarios, spotter models, and clock-display settings.

these files can contain private account, network, pairing, or usage data. their contents were not opened, copied, or committed to this repository.

## documentation comparison

the [Plum device profile](https://hackalice.me/devices/station-lite2/) identifies the family as Amlogic AXG / A113X with four Cortex-A53 cores, NAND/UBI storage, and a combined wireless subsystem. the locally observed device tree agrees on Plum and AXG.

the [LED recipe](https://hackalice.me/recipes/led/) describes the Plum-specific nine-channel RGB sysfs interface and stock `led_ring_fb` trigger. the live device-tree and sysfs mappings now identify the ring controller as AW9110 and the clock controller as IS31FL3236. see [LED hardware mapping](led-hardware-mapping.md).

## open items

- identify the exact W1 radio variant and module vendor from a reliable board-level part number.
- map the IS31FL3236 and AW9110 outputs to physical board connections only if a verified schematic or safe observation is available.
- capture actual ambient-light changes over time before evaluating the calibration.
- record input-device names and capabilities only; do not collect user keypress or touch activity.
