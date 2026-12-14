# live system survey

observations collected from the running yandex plum evt2 on 14 december 2026. this is a read-only snapshot. values such as temperature free memory and open listeners can change between boots.

## firmware and hardware

| item | live observation |
| --- | --- |
| device-tree model | Yandex Plum EVT2 |
| hostname | AliceUwU |
| firmware | `0.376.1.33.4897198758.20261127.140.EXP` |
| kernel | Linux 4.9.113 aarch64 PREEMPT |
| cpu architecture | armv8-a with four processors |
| memory | 243488 kB total |
| available memory at capture | 144128 kB |
| thermal zone | `soc_thermal` |
| temperature at capture | 43000 millidegrees celsius |

the device page on hackalice.me describes the plum platform as amlogic axg / a113x with four cortex-a53 cores. its published kernel baseline is 4.9.68. this unit currently reports 4.9.113.

## flash and mounts

the mtd table contains bootloader tpl boot system nv bkupgrade recovery and recovery_fs partitions.

- `/` is `ubi0:rootfs` and mounts read-only after boot.
- `/bkupgrade` is a separate ubifs mount and is read-write.
- `/data` is a symlink to `/bkupgrade/data`.

custom scripts and packages are kept under `/data/opt`. system edits under `/etc` require the root filesystem to be remounted read-write.

## boot and quasar

the system uses busybox init and `/etc/init.d/rcS`.

- `S00hostname` reads `/etc/hostname.conf` and applies the locale-specific hostname.
- `S98cpu-clock` starts the custom temperature display and sets the ring colors.
- `S99quasar` invokes `/system/vendor/quasar/onboot.sh`.
- `quasar_launcher2` starts several roles of `/system/vendor/quasar/maind`.

the running roles observed in the process list were `platformd`, `mediad`, `telemetry`, `updatesd`, and `fluent-bitd`. they are roles of the same `maind` binary.

## audio

the active Quasar configuration uses two microphone channels and one speaker reference channel. it converts 48 khz input to 16 khz output and uses `vqe_0` as its main channel.

the ALSA diagnostics map labels `raw_mic_0` and `raw_mic_1` as microphone channels. `raw_spk_0` is explicitly labelled as feedback. the default ALSA capture pcm selects the two PDM microphone channels and a hardware feedback channel.

see [audio routing](audio-routing.md) for the full channel map and the limits of what this configuration proves.

## bluetooth

the running stack contains `bluetoothd`, `bluealsa`, `bluealsa-aplay`, and the default BlueZ agent. the startup scripts are `S50hci0` through `S54default-bluez-agent`.

the helper `yandex-wifichipmodel` reports `Amlogic`. the adapter uses the Amlogic branch in `S50hci0`, which attaches the controller through `hciattach` on `ttyS1`.

## packages

the installed package client is `/data/opt/bin/yse`. it supports Entware packages and GitHub `.yap` registries. the installed list includes Entware base utilities and Fastfetch 2.70.0 from the yapkg registry.

no YAM daemon process or YAM web listener was found in the captured state. YSE and YAM are different tools.

## network listeners

the listener snapshot included SSH on 2222 and ADB on 5555 bound to all interfaces. Zenoh on 7447 and SIP on 5081 were also present. DNS on 53 and multiple Quasar listeners were loopback-only.

keep router port forwarding disabled for maintenance ports and limit access to a trusted LAN. this report omits local network addresses and authentication data.

## display and ring

the kernel exposes nine RGB ring channels and white clock segment leds. the custom script displays the SOC temperature on the clock and the startup hook sets a static three-color ring. the captured temperature was 43 degrees celsius.

see [custom display and rgb ring](custom-display-and-rgb-ring.md) for the exact brightness values and script paths.

## references

- [plum device profile](https://hackalice.me/devices/station-lite2/)
- [quasar architecture](https://hackalice.me/internals/architecture/)
- [voice path](https://hackalice.me/internals/voice/)
- [yse package manager](https://hackalice.me/packages/)
- [led patterns](https://hackalice.me/recipes/led/)

## open items

- verify bluetooth pairing database cleanup with commands supported by the installed BlueZ version.
- verify the custom startup hook after firmware updates.
- investigate the reported clock blanking only if it recurs.
- keep the custom audio path description aligned with measured ALSA routing.
