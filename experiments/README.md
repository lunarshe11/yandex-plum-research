# experiments and open items

## completed observations

### filesystem survey

inspected the device's /data, /etc, and /system layout during the sessions. persistent custom work was kept under /bkupgrade/data/opt where possible.

### temperature source

read the thermal sensor at /sys/class/thermal/thermal_zone0/temp. the value is in millidegrees celsius and was used by the clock display script.

### led interface and controller mapping

confirmed that all nine rgb ring sysfs entries resolve to the AW9110 at I2C 1-005b. the device tree maps three zones with red, green, and blue channels.

confirmed that all 36 white clock entries resolve to the IS31FL3236 at I2C 0-003f. its device tree defines 36 labelled LED children.

the custom CPU display uses the IS31FL3236-backed clock outputs. the static three-color ring uses the AW9110-backed outputs.

see [LED hardware mapping](../reports/led-hardware-mapping.md).

### touch and light sensors

the AW9610x driver identifies the capacitive sensor as AW96103, with chip id 0xa9610b00. the LTR308ALS01 is exposed through IIO and reports a 0.4 second integration time at 40 hz in the captured state.

### wireless hardware

the live device tree and SDIO driver stack identify an Amlogic W1-style radio path. all seven SDIO functions report 0x8888:0x8888 and bind to aml_w1_sdio. Bluetooth initialization uses the Amlogic branch and ttyS1.

W155S1 / W155S2 is a likely family match based on public driver notes, but the exact chip variant and module vendor are not confirmed.

see [wireless hardware identification](../reports/wireless-hardware.md).

### fastfetch

configured a local logo file and fastfetch jsonc configuration. the user confirmed the output worked.

### fastfetch and system statistics

ran Fastfetch 2.70.0 without a logo and recorded the Buildroot version, board, kernel, CPU, total and used RAM, swap state, and filesystem usage. the report includes both the Fastfetch output and a nearby /proc/meminfo sample.

see [fastfetch and system stats](../reports/fastfetch-and-system-stats.md).

### custom sounds and startup chime

confirmed the built-in GStreamer playback path through maind --gst-launch and documented a local file example plus an optional S98chime init script. the example remains uninstalled. the stock no_boot_sound marker was left untouched because its meaning was not confirmed.

see [custom sounds and boot chime](../reports/custom-sounds-and-boot-chime.md).

### ota mirror

recorded the user-provided Plum OTA server, metadata schema, and supplied version 0.379.1.10.4923759374.20261207.143 manifest. HTTP requests timed out during availability testing. the manifest is marked as supplied and unverified, and no update was installed.

see [OTA server report](../reports/ota-server.md).

### bluetooth

changed the bluetooth alias to AliceUwU-BT, changed the Name setting in /etc/bluetooth/main.conf, enabled power, discoverability, and pairing, then rebooted the device. a phone screenshot confirmed a connection to AliceUwU-BT using sbc media audio.

## pending items

- confirm the exact W1 chip variant and module vendor from a model-specific identifier.
- verify bluetooth pairing database cleanup with commands supported by the installed BlueZ version.
- investigate the reported short display blank interval only if it recurs.
- test the cpu display startup hook after a cold boot.
- document any future audio routing experiments only after a repeatable test confirms the result.
- map controller outputs to physical board traces only with reliable board documentation.

## evidence policy

session notes and user-provided screenshots are treated as evidence for the specific observations they show. live device-tree and sysfs links take priority over assumptions based on I2C addresses. a command being issued is not proof that its intended effect persisted. record the actual output and mark uncertain results as pending.
