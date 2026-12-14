# system changes

this report records custom changes made during the device sessions. the live system survey records the current observed state.

## hostname

the hostname configuration in `/etc/hostname.conf` was changed by the user. the locale entries map to `AliceUwU`. `/etc/init.d/S00hostname` applies the configured hostname during startup.

the current live hostname was verified as `AliceUwU`.

## cpu temperature display

- script: `/bkupgrade/data/opt/bin/cpu-clock.sh`.
- sensor: `/sys/class/thermal/thermal_zone0/temp`.
- output: two numeric digits and the degree indicator.
- refresh interval: 0.5 seconds.
- segment brightness: 65.
- unchanged segment values are not rewritten.

## static rgb ring

the `S98cpu-clock` hook sets red ring 1, green ring 2, and blue ring 3 to brightness 255. the other six ring channels are set to zero. every ring trigger is changed to `none`.

## boot integration

`/etc/init.d/S98cpu-clock` starts the custom display script and applies the ring colors. the script is stored on the persistent `/bkupgrade/data` filesystem. the init hook is stored on the root filesystem and was created while `/` was mounted read-write.

the root filesystem normally returns to read-only after boot. verify the hook after firmware updates or factory resets.

## shell and fastfetch

the custom interactive shell setup is stored in:

- `/etc/profile.d/alice-shell.sh`
- `/data/opt/etc/shrc`

the setup provides an `AliceUwU` prompt and runs Fastfetch once in an interactive shell.

## bluetooth

the bluetooth alias was changed to `AliceUwU-BT`. the daemon configuration in `/etc/bluetooth/main.conf` was updated to use the same name. the adapter was powered on and made discoverable and pairable with no discoverable timeout.

a phone screenshot confirmed a connected device named `AliceUwU-BT` using the SBC codec. deletion of every previous pairing was not confirmed.

## backup

a backup of the bluetooth configuration was created at:

`/bkupgrade/data/opt/etc/main.conf.bluetooth.bak`

no passwords private keys or device identifiers are included in this report.
