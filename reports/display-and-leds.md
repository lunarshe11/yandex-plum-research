# display and led experiments

## ring test

the three ring channels were addressed through the linux led class:

- plum:red:ring1
- plum:green:ring2
- plum:blue:ring3

all three were set to brightness 255. the user confirmed the ring and display setup was working during the session.

## clock display

the clock display exposes individual white led entries:

- clockA0 through clockH3
- clockDEGREE

the cpu temperature script writes the required segment brightness values to show a numeric temperature and a degree marker.

## temperature source

the sensor path is:

/sys/class/thermal/thermal_zone0/temp

the value is reported in millidegrees celsius. divide by 1000 to obtain degrees celsius.

## script

persistent script:

/bkupgrade/data/opt/bin/cpu-clock.sh

startup hook:

/etc/init.d/S98cpu-clock

the script uses a five-second update interval. it was changed to update only segment values that differ from the current display state, to reduce unnecessary writes and visible flicker.

## observed limitation

the user previously reported a short blank interval on the display. a fully measured cause was not established in the available session notes. do not attribute it to a specific driver or process without a new trace.
