# experiments and open items

## completed observations

### filesystem survey

inspected the device's /data, /etc, and /system layout during the sessions. persistent custom work was kept under /bkupgrade/data/opt where possible.

### temperature source

read the thermal sensor at /sys/class/thermal/thermal_zone0/temp. the value is in millidegrees celsius and was used by the clock display script.

### led interface

identified the ring and clock display entries under /sys/class/leds. set the red, green, and blue ring channels to brightness 255.

### fastfetch

configured a local logo file and fastfetch jsonc configuration. the user confirmed the output worked.

### bluetooth

changed the bluetooth alias to AliceUwU-BT, changed the Name setting in /etc/bluetooth/main.conf, enabled power, discoverability, and pairing, then rebooted the device. a phone screenshot confirmed a connection to AliceUwU-BT using sbc media audio.

## pending items

- verify bluetooth daemon name and discoverability after reboot.
- confirm whether old pairings remain in the bluez database.
- investigate the reported short display blank interval only if it recurs.
- test the cpu display startup hook after a cold boot.
- document any future audio routing experiments only after a repeatable test confirms the result.

## evidence policy

session notes and user-provided screenshots are treated as evidence for the specific observations they show. a command being issued is not proof that its intended effect persisted. record the actual output and mark uncertain results as pending.
