# bluetooth configuration

## daemon configuration

configuration file:

/etc/bluetooth/main.conf

the [General] section originally contained:

Name = Yandex.Lite-gen2

it was changed to:

Name = AliceUwU-BT

a backup was saved at:

/bkupgrade/data/opt/etc/main.conf.bluetooth.bak

## live adapter alias

the bluetoothctl command system-alias AliceUwU-BT completed successfully.

the live adapter initially reported the old daemon name while showing the new alias. the configuration file change was intended to set the daemon name on its next start.

## discovery and pairing

the adapter was powered on. discoverable mode and pairable mode were enabled, with discoverable timeout set to zero.

the phone screenshot later confirmed that AliceUwU-BT appeared in the paired devices list and was connected for media audio using the sbc codec.

## pairing database cleanup

the attempt to enumerate existing pairings with bluetoothctl paired-devices did not work on this device's bluetoothctl build. therefore, deletion of all previously paired devices is not confirmed by the available command output.

do not report the pairing database as cleared until it has been enumerated with a command supported by this bluez version and the result has been checked.

## pending verification

- confirm the adapter name after a full reboot.
- confirm discoverable and pairable state after reboot.
- inspect the bluez storage using the installed bluez version's supported commands before attempting bulk pairing removal.
