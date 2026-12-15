# yandex plum research

![platform](https://img.shields.io/badge/platform-plum-6655cc?style=flat-square)
![architecture](https://img.shields.io/badge/arch-aarch64-333333?style=flat-square)
![kernel](https://img.shields.io/badge/kernel-4.9.113-333333?style=flat-square)
![status](https://img.shields.io/badge/status-active-2f8f5b?style=flat-square)

field notes and experiments on a rooted yandex station lite 2 based on the plum platform.

this repository tracks the device as it is running. reports separate direct observations from assumptions and open questions. prose stays lowercase while paths, command names, and upstream identifiers keep their original spelling.

> current target: **Yandex Plum EVT2**
>
> previously verified device hostname: `AliceUwU`
>
> bluetooth identity: `AliceUwU-BT`
>
> last full system survey: **14 december 2026**

## at a glance

| component | observed configuration |
| --- | --- |
| platform | plum / amlogic axg |
| board | Yandex Plum EVT2 |
| firmware | `0.376.1.33.4897198758.20261127.140.EXP` |
| kernel | `Linux 4.9.113` |
| architecture | aarch64 |
| cpu | 4 cores, up to 1.20 ghz |
| memory | 237.78 MiB total |
| root filesystem | UBIFS read-only after boot |
| persistent data | `/bkupgrade/data` |

## custom work

| feature | implementation | state |
| --- | --- | --- |
| cpu temperature clock | `cpu-clock.sh`, two digits and degree indicator, 0.5 s refresh | verified |
| static rgb ring | red ring 1, green ring 2, blue ring 3 at brightness 255 | verified |
| shell prompt | green `AliceUwU` prompt with blue working directory | verified |
| fastfetch | local logo and jsonc configuration | verified |
| bluetooth identity | `AliceUwU-BT`, phone connection using SBC | verified |
| locale hostname cleanup | remove `device_id` suffix; set arabic locale names to `Yasmina-lite` | documented, pending live verification |

the cpu display uses the IS31FL3236 at I2C `0-003f`. the ring uses the AW9110 at I2C `1-005b`. see the [custom display report](reports/custom-display-and-rgb-ring.md) and [LED hardware map](reports/led-hardware-mapping.md).

## hostname and bluetooth identity

the previously verified active hostname is `AliceUwU`. the requested locale configuration is:

| locale | intended name |
| --- | --- |
| `RU_RU` | retain the original yandex-branded default; exact value pending capture |
| `SA_AR` | `Yasmina-lite` |
| `EG_AR` | `Yasmina-lite` |

the requested startup-script cleanup is to remove the `device_id` suffix from the constructed `HOSTNAME` in `/etc/init.d/S00hostname`, without changing the existing locale-selection logic.

the bluetooth name and alias are `AliceUwU-BT`. hostname and bluetooth identity are separate settings.

the locale hostname edits are documented as requested, not claimed as applied. see [hostname and bluetooth identity](reports/hostname-and-bluetooth-identity.md) for the full details and reboot verification checklist.

## diagrams

### board and peripherals

![plum hardware map](assets/plum-hardware-map.svg)

[open hardware map](assets/plum-hardware-map.svg)

### audio routing

![plum audio routing](assets/plum-audio-routing.svg)

[open audio routing diagram](assets/plum-audio-routing.svg)

### startup chime

![plum startup sound flow](assets/plum-startup-sound.svg)

[open startup sound diagram](assets/plum-startup-sound.svg)

## fastfetch snapshot

Fastfetch 2.70.0 was run on the device with the logo disabled.

```text
OS       Buildroot 2020.02.1 aarch64
Host     Yandex Plum EVT2
Kernel   Linux 4.9.113
CPU      axg (4) @ 1.20 GHz
Memory   97.72 MiB / 237.78 MiB (41%)
Swap     Disabled
Disk (/) 56.24 MiB / 64.84 MiB (87%) [Read-only]
```

run the same logo-free view with:

```sh
/data/opt/bin/fastfetch --logo none \\
  --structure os:host:kernel:uptime:shell:terminal:cpu:memory:swap:disk
```

see [fastfetch and system stats](reports/fastfetch-and-system-stats.md) for the full snapshot and `/proc/meminfo` values.

## custom sounds

the firmware includes GStreamer in `maind`. a local file can be played through the ALSA default route:

```sh
cd /system/vendor/quasar
LD_LIBRARY_PATH=/system/vendor/quasar:libs ./maind --gst-launch \\
  "filesrc location=/data/sounds/chime.mp3 ! decodebin ! audioconvert ! audioresample ! alsasink"
```

the optional startup-chime init example is in [`examples/S98chime.example`](examples/S98chime.example). it is documentation only and has not been installed on the device. see [custom sounds and boot chime](reports/custom-sounds-and-boot-chime.md) before using it.

## ota mirror

the supplied Plum OTA mirror is [`http://144.76.194.29:62891/`](http://144.76.194.29:62891/) with the [Plum directory](http://144.76.194.29:62891/plum/). a sample `metadata.json` is in [`examples/metadata.json.example`](examples/metadata.json.example). requests to the mirror timed out during the last availability check, so the manifest is recorded as user-supplied and unverified.

the supplied manifest advertises version `0.379.1.10.4923759374.20261207.143` and marks it critical. no OTA was downloaded or installed. read [the OTA report](reports/ota-server.md) before using the mirror.

## research reports

### device and firmware

- [device baseline](reports/device-baseline.md)
- [hardware inventory](reports/hardware-inventory.md)
- [live system survey](reports/live-system-survey.md)
- [system changes](reports/system-changes.md)
- [hostname and bluetooth identity](reports/hostname-and-bluetooth-identity.md)
- [OTA server and metadata](reports/ota-server.md)

### audio and bluetooth

- [audio routing](reports/audio-routing.md)
- [VQE and microphone health investigation](reports/vqe-microphone-health-investigation.md)
- [text input and voice output](reports/text-input-and-voice-output.md)
- [custom sounds and boot chime](reports/custom-sounds-and-boot-chime.md)
- [bluetooth configuration](reports/bluetooth.md)
- [wireless hardware identification](reports/wireless-hardware.md)

### display and shell

- [stock clock animations](reports/stock-clock-animations.md)
- [custom display and rgb ring](reports/custom-display-and-rgb-ring.md)
- [LED hardware mapping](reports/led-hardware-mapping.md)
- [display and led experiments](reports/display-and-leds.md)
- [shell and fastfetch](reports/shell-and-fastfetch.md)
- [fastfetch and system stats](reports/fastfetch-and-system-stats.md)

### experiment log

- [experiments and open items](experiments/README.md)

## repository layout

```text
.
├── README.md
├── assets
│   ├── plum-audio-routing.svg
│   ├── plum-hardware-map.svg
│   └── plum-startup-sound.svg
├── examples
│   ├── S98chime.example
│   └── metadata.json.example
├── reports
│   ├── clock-animations.md
│   ├── audio-routing.md
│   ├── bluetooth.md
│   ├── custom-display-and-rgb-ring.md
│   ├── custom-sounds-and-boot-chime.md
│   ├── device-baseline.md
│   ├── display-and-leds.md
│   ├── fastfetch-and-system-stats.md
│   ├── hardware-inventory.md
│   ├── hostname-and-bluetooth-identity.md
│   ├── led-hardware-mapping.md
│   ├── live-system-survey.md
│   ├── ota-server.md
│   ├── shell-and-fastfetch.md
│   ├── system-changes.md
│   ├── text-input-and-voice-output.md
│   ├── vqe-microphone-health-investigation.md
│   └── wireless-hardware.md
├── scripts
│   └── play-clock-animation.sh
└── experiments
    └── README.md
```

## evidence and scope

- live shell output takes priority over generic documentation.
- screenshots confirm only what is visible in them.
- command execution does not prove that a change survived reboot.
- untested behavior stays marked as pending.
- no passwords, private keys, pairing secrets, local ip addresses, or account tokens belong in this repository.
- no firmware binaries or proprietary system components are mirrored here.

## references

- [hackalice.me](https://hackalice.me/)
- [plum device profile](https://hackalice.me/devices/station-lite2/)
- [quasar architecture](https://hackalice.me/internals/architecture/)
- [own sounds and startup chime](https://hackalice.me/recipes/sounds/)
- [voice path](https://hackalice.me/internals/voice/)
- [yse package manager](https://hackalice.me/packages/)
- [led patterns](https://hackalice.me/recipes/led/)
