# fastfetch and system snapshot

live Fastfetch 2.70.0 output collected on the running Yandex Plum EVT2 on 14 december 2026. the command disabled the logo and selected only system modules. local IP and terminal color blocks were deliberately omitted from the report.

## command

```sh
/data/opt/bin/fastfetch --logo none \
  --structure os:host:kernel:uptime:shell:terminal:cpu:memory:swap:disk
```

## output

```text
OS       Buildroot 2020.02.1 aarch64
Host     Yandex Plum EVT2
Kernel   Linux 4.9.113
Uptime   28 mins
Shell    sh
Terminal dropbear
CPU      axg (4) @ 1.20 GHz
Memory   97.72 MiB / 237.78 MiB (41%)
Swap     Disabled
Disk (/) 56.24 MiB / 64.84 MiB (87%) - ubifs [Read-only]
Disk (/tee) 396.00 KiB / 1.00 MiB (39%) - jffs2 [Read-only]
```

## memory details

the Fastfetch snapshot reported 237.78 MiB total RAM and 97.72 MiB used (41%).

a nearby read of `/proc/meminfo` reported:

| field | value |
| --- | ---: |
| `MemTotal` | 243488 kB |
| `MemFree` | 86652 kB |
| `MemAvailable` | 143472 kB |
| `Buffers` | 0 kB |
| `Cached` | 50108 kB |
| `SwapTotal` | 0 kB |

`MemTotal` converts to 237.78 MiB. `MemAvailable` converts to about 140.1 MiB. Fastfetch's used-memory calculation is not the same as `MemTotal - MemAvailable`; the latter accounts for reclaimable memory differently.

## storage

the root filesystem is 64.84 MiB, with 56.24 MiB used (87%) in the snapshot. it is mounted read-only after normal boot. `/tee` is a separate 1 MiB JFFS2 mount.

the read-write `/bkupgrade` volume was 87.2 MiB total, with 22.0 MiB used and 60.8 MiB available in the system survey.

## cpu

Fastfetch identifies the CPU as `axg (4) @ 1.20 GHz`. cpu0 uses the `interactive` governor. the available frequency steps are 100, 250, 500, 667, 1000, and 1200 MHz.

the thermal sensor is separate from Fastfetch's standard CPU line. `/sys/class/thermal/thermal_zone0/temp` read 43000 millidegrees celsius during the same survey, which is 43 degrees celsius.

## logo-free profiles

for a one-off compact display:

```sh
/data/opt/bin/fastfetch --logo none
```

for a concise hardware summary without local addresses:

```sh
/data/opt/bin/fastfetch --logo none \
  --structure os:host:kernel:cpu:memory:swap:disk
```

this report documents the command and captured output. the installed `/etc/fastfetch/config.jsonc` was not changed.
