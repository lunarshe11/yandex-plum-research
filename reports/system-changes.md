# system changes

this report records changes made during the device sessions. a listed file or service was created or edited during the work, but long-term behavior should still be checked after firmware updates.

## hostname

the hostname configuration was changed by the user. the device was subsequently referred to as AliceUwU in the shell prompt and session notes.

## cpu temperature display

- created /bkupgrade/data/opt/bin/cpu-clock.sh.
- the script reads /sys/class/thermal/thermal_zone0/temp.
- it converts the sensor reading from millidegrees celsius and displays the temperature with a degree marker.
- the display update interval was set to five seconds.
- the script was adjusted to avoid writing unchanged segment brightness values.

## boot startup

created /etc/init.d/S98cpu-clock to start the temperature display and set the ring channels during startup.

the root filesystem was remounted read-write to create the init script. verify that the file remains present and executable after a firmware update or factory reset.

## ring channels

the following channels were set to full brightness:

- /sys/class/leds/plum:red:ring1
- /sys/class/leds/plum:green:ring2
- /sys/class/leds/plum:blue:ring3

## backups

before editing the bluetooth configuration, a backup was created at:

/bkupgrade/data/opt/etc/main.conf.bluetooth.bak

no credentials or device identifiers are included in this report.
