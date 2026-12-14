# hostname and bluetooth identity

this report documents the hostname layout requested for the plum device. it describes the intended configuration and does not claim that the live files have already been changed.

## hostname configuration

the device uses `/etc/hostname.conf` with three locale-specific entries:

- `RU_RU`: the existing yandex-branded default name. the exact original string is not yet confirmed and must be read from the device before editing.
- `SA_AR`: `Yasmina-lite`.
- `EG_AR`: `Yasmina-lite`.

the two arabic locale entries are intended to use the same short hostname. preserve the original russian entry until its exact value is recovered from the current file.

## startup script

`/etc/init.d/S00hostname` applies the selected name during boot.

the requested cleanup is to remove the `device_id` suffix from both places where the script constructs the hostname:

- the value assigned to `HOSTNAME`;
- any concatenation or formatting that appends `device_id` to the selected locale name.

the startup script should continue to use the platform's existing locale-selection mechanism. do not replace unrelated startup logic.

## bluetooth name

the bluetooth adapter name and alias should be:

```text
AliceUwU-BT
```

the BlueZ configuration is `/etc/bluetooth/main.conf`, under `[General]`, with `Name = AliceUwU-BT`. the runtime adapter alias should match. bluetooth naming is independent from the Linux hostname.

## verification checklist

after applying the change on the device:

1. inspect all three locale entries in `/etc/hostname.conf`;
2. inspect `/etc/init.d/S00hostname` and confirm no `device_id` is appended to `HOSTNAME`;
3. reboot and verify the active hostname for the current locale;
4. run `bluetoothctl show` and confirm both `Name` and `Alias` show `AliceUwU-BT`;
5. confirm the bluetooth adapter remains powered and discoverable if discoverability is required.

## current evidence and limitations

the previous session reported the live hostname as `AliceUwU` and the bluetooth alias as `AliceUwU-BT`. however, the exact original `RU_RU` value was not captured in the repository evidence. the requested yandex-branded string is therefore intentionally left unresolved instead of being guessed.

no passwords, bluetooth pairing keys, hardware addresses, or local network details belong in this report.
