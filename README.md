# yandex plum research

![platform](https://img.shields.io/badge/platform-plum-6655cc?style=flat-square)
![architecture](https://img.shields.io/badge/arch-aarch64-333333?style=flat-square)
![kernel](https://img.shields.io/badge/kernel-4.9.113-333333?style=flat-square)
![status](https://img.shields.io/badge/status-active-2f8f5b?style=flat-square)

field notes and experiments on a rooted yandex station lite 2 based on the plum platform.

this repository tracks the device as it is running. reports separate direct observations from assumptions and open questions. paths and command names keep their original spelling while the prose stays lowercase.

> current target: **Yandex Plum EVT2**
>
> device hostname: `AliceUwU`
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
| cpu | 4 cores |
| memory | 243488 kB |
| root filesystem | UBIFS read-only after boot |
| persistent data | `/bkupgrade/data` |

## custom work

| feature | implementation | state |
| --- | --- | --- |
| cpu temperature clock | `cpu-clock.sh` reads the soc thermal sensor and draws two digits plus a degree mark | verified |
| static rgb ring | red ring 1 + green ring 2 + blue ring 3 at brightness 255 | verified |
| shell prompt | green `AliceUwU` prompt with blue working directory | verified |
| fastfetch | local logo and jsonc configuration | verified |
| bluetooth identity | `AliceUwU-BT` alias with discovery and pairing enabled | phone connection verified |

the cpu display updates every 0.5 seconds. the current custom ring uses three selected channels and turns the remaining six off. the ring is driven by the AW9110 at I2C 1-005b, while the clock display is driven by the IS31FL3236 at I2C 0-003f. see the [custom display report](reports/custom-display-and-rgb-ring.md) and [LED hardware map](reports/led-hardware-mapping.md).

## research reports

### device and firmware

- [device baseline](reports/device-baseline.md)
- [hardware inventory](reports/hardware-inventory.md)
- [live system survey](reports/live-system-survey.md)
- [system changes](reports/system-changes.md)

### audio and bluetooth

- [audio routing](reports/audio-routing.md)
- [bluetooth configuration](reports/bluetooth.md)
- [wireless hardware identification](reports/wireless-hardware.md)

### display and shell

- [custom display and rgb ring](reports/custom-display-and-rgb-ring.md)
- [LED hardware mapping](reports/led-hardware-mapping.md)
- [display and led experiments](reports/display-and-leds.md)
- [shell and fastfetch](reports/shell-and-fastfetch.md)

### experiment log

- [experiments and open items](experiments/README.md)

## repository layout

```text
.
├── README.md
├── reports
│   ├── audio-routing.md
│   ├── bluetooth.md
│   ├── custom-display-and-rgb-ring.md
│   ├── device-baseline.md
│   ├── display-and-leds.md
│   ├── hardware-inventory.md
│   ├── led-hardware-mapping.md
│   ├── live-system-survey.md
│   ├── shell-and-fastfetch.md
│   ├── system-changes.md
│   └── wireless-hardware.md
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
- [voice path](https://hackalice.me/internals/voice/)
- [yse package manager](https://hackalice.me/packages/)
- [led patterns](https://hackalice.me/recipes/led/)
