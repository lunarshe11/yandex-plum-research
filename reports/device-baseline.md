# device baseline

## observed platform

the device identifies as a yandex plum evt2 / yandex-lite-gen2-mewz platform.

| item | observed value |
| --- | --- |
| platform | plum |
| architecture | aarch64 |
| userspace base | buildroot 2020.02.1 |
| kernel | linux 4.9.113 |
| soc | amlogic axg |
| cpu | 4 cores at up to 1.20 ghz |
| ram | about 237.78 mib |

these values came from shell inspection during the device sessions. they describe the tested unit and firmware state, not every plum-based device.

## filesystem and mounts

- the root filesystem is a ubifs volume and normally comes up read-only.
- /bkupgrade is a separate ubifs mount and was observed read-write.
- /data resolves to /bkupgrade/data.
- remounting / read-write allowed changes to files under /etc during the session.
- a reboot may restore the root mount to read-only. verify mount state before editing system files.

## useful observed paths

- /sys/class/thermal/thermal_zone0/temp: thermal sensor value in millidegrees celsius.
- /sys/class/leds/plum:red:ring1: red ring channel.
- /sys/class/leds/plum:green:ring2: green ring channel.
- /sys/class/leds/plum:blue:ring3: blue ring channel.
- /sys/class/leds/plum:white:clockA0 through clockH3: clock display segments.
- /sys/class/leds/plum:white:clockDEGREE: degree indicator.
- /etc/bluetooth/main.conf: bluetooth daemon configuration.

## storage layout used for custom files

custom scripts and persistent data were placed under /bkupgrade/data/opt. this location survives independently of the read-only root mount in the observed setup.
