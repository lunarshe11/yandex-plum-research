# Yandex Plum Research

<p align="center">
  <img src="https://img.shields.io/badge/device-Station%20Lite%202-6655cc?style=for-the-badge" alt="Station Lite 2">
  <img src="https://img.shields.io/badge/platform-Plum-20232a?style=for-the-badge" alt="Plum">
  <img src="https://img.shields.io/badge/architecture-AArch64-34495e?style=for-the-badge" alt="AArch64">
  <img src="https://img.shields.io/badge/kernel-4.9.113-34495e?style=for-the-badge" alt="Linux 4.9.113">
</p>

**A technical field notebook for a rooted Yandex Station Lite 2 (Plum EVT2).**

This repository documents the hardware, Linux userspace, Quasar services, audio pipeline, VQE behavior, peripheral control, firmware observations, and reversible customizations of one test device. It is an evidence-led research project, not a firmware distribution.

> **Research target** · Yandex Plum EVT2  
> **Observed hostname** · `AliceUwU`  
> **Observed firmware** · `0.376.1.33.4897198758.20261127.140.EXP`  
> **Last consolidated review** · 15 December 2026

---

## Project map

| Domain | What is documented | Entry point |
| --- | --- | --- |
| Platform | Board identity, kernel, storage and hardware inventory | [Device baseline](reports/device-baseline.md) |
| Runtime | Quasar launcher, daemon roles and logging boundaries | [Quasar architecture](reports/quasar-architecture.md) |
| Audio | ALSA capture map, VQE profiles, signal path and model assets | [Audio stack and VQE](reports/audio-stack-and-vqe.md) |
| Microphone diagnostics | BrokenMicDetector, protobuf schema, config uncertainty and privacy | [Broken mic detector](reports/broken-mic-detector.md) |
| Configuration | Local defaults, runtime sync model and safe inspection boundaries | [Configuration and privacy](reports/configuration-sync-and-privacy.md) |
| Research tracking | Evidence coverage, compatibility fingerprints and next questions | [Status and roadmap](reports/research-status-and-roadmap.md) |
| Peripherals | Display, LEDs, clock animations and hardware mapping | [LED hardware map](reports/led-hardware-mapping.md) |
| Connectivity | Bluetooth and wireless hardware | [Bluetooth](reports/bluetooth.md) |
| Firmware | OTA metadata and update observations | [OTA report](reports/ota-server.md) |

## Device snapshot

| Property | Observed value |
| --- | --- |
| Platform / board | Yandex Plum EVT2 |
| SoC family | Amlogic AXG |
| Architecture | AArch64 |
| Userspace | Buildroot 2020.02.1 |
| Kernel | Linux 4.9.113 |
| CPU | 4 cores, up to 1.20 GHz |
| Memory | Approximately 237.78 MiB |
| Root filesystem | UBIFS, normally read-only after boot |
| Persistent data | `/bkupgrade/data` |
| ALSA card | `AML-AUGESOUND` |

These values describe the inspected unit and firmware state. They should not be assumed to apply to every Station Lite 2 hardware revision or firmware build. See [device baseline](reports/device-baseline.md) and [hardware inventory](reports/hardware-inventory.md).

## System architecture

The observed runtime is launched by `quasar_launcher2` and includes separate processes such as `platformd`, `mediad`, `updatesd`, `telemetry`, and `fluent-bitd`. The process inventory and known responsibilities are summarized below; this is not a complete IPC map.

```mermaid
flowchart TD
    A[quasar_launcher2] --> B[platformd]
    A --> C[mediad]
    A --> D[updatesd]
    A --> E[telemetry]
    A --> F[fluent-bitd]
    B --> G[Voice and Alice capabilities]
    B --> H[VQE and microphone state]
    C --> I[GStreamer and ALSA]
    H --> J[Speech processing]
    I --> K[Speaker output]
```

See [Quasar architecture](reports/quasar-architecture.md) for process-level observations and limitations.

## Audio and microphone research

The tested unit exposes a multichannel ALSA capture path. The current VQE profile reports a dual-microphone layout (`DUAL_D425`) and `HEALTHIEST` selection mode. The configured channel map distinguishes two microphone channels from a speaker-feedback reference channel.

The BrokenMicDetector investigation has identified:

- a local firmware setting with `brokenMicDetector.enabled: true`;
- detector and logger strings in the installed `maind` binary;
- a runtime configuration subscription handler;
- a public `TYPE_BROKEN_MIC_INFO` protobuf schema containing RMS-ratio and verdict fields;
- an audio payload field in that same schema.

**Important unresolved point:** the effective Plum runtime value of `sendAudioData` has not been established. Public values from other Yandex models are not evidence of the Plum runtime setting. The message schema can carry audio, so it must not be treated as a metadata-only diagnostic channel.

Read the detailed reports: [Audio stack and VQE](reports/audio-stack-and-vqe.md) · [BrokenMicDetector](reports/broken-mic-detector.md) · [Configuration and privacy](reports/configuration-sync-and-privacy.md) · [Full VQE investigation](reports/vqe-microphone-health-investigation.md).

## Hardware and audio diagrams

### Board and peripherals

![Plum hardware map](assets/plum-hardware-map.svg)

[Open hardware map](assets/plum-hardware-map.svg)

### Audio routing

![Plum audio routing](assets/plum-audio-routing.svg)

[Open audio routing diagram](assets/plum-audio-routing.svg)

### Startup sound flow

![Startup sound flow](assets/plum-startup-sound.svg)

[Open startup sound diagram](assets/plum-startup-sound.svg)

## Customizations and experiments

The repository also tracks device customizations and experiments, including:

- CPU temperature clock display;
- static RGB ring control;
- shell prompt and Fastfetch configuration;
- Bluetooth naming;
- display segments and clock animations;
- custom sound playback and an optional startup-chime example.

The reports distinguish a change that was applied and observed from a proposal or reboot-pending change. Examples are not automatically installed on the device. Review the relevant report before using any script.

## Report index

### Platform and runtime

- [Device baseline](reports/device-baseline.md)
- [Hardware inventory](reports/hardware-inventory.md)
- [Live system survey](reports/live-system-survey.md)
- [Quasar architecture](reports/quasar-architecture.md)
- [System changes](reports/system-changes.md)
- [Fastfetch and system statistics](reports/fastfetch-and-system-stats.md)

### Audio and voice

- [Audio routing](reports/audio-routing.md)
- [Audio stack and VQE](reports/audio-stack-and-vqe.md)
- [VQE microphone-health investigation](reports/vqe-microphone-health-investigation.md)
- [BrokenMicDetector and protocol](reports/broken-mic-detector.md)
- [Configuration sync and privacy](reports/configuration-sync-and-privacy.md)
- [Text input and voice output](reports/text-input-and-voice-output.md)
- [Custom sounds and boot chime](reports/custom-sounds-and-boot-chime.md)

### Firmware and connectivity

- [OTA server and metadata](reports/ota-server.md)
- [Bluetooth configuration](reports/bluetooth.md)
- [Wireless hardware](reports/wireless-hardware.md)
- [Hostname and Bluetooth identity](reports/hostname-and-bluetooth-identity.md)

### Display and shell

- [Stock clock animations](reports/stock-clock-animations.md)
- [Custom display and RGB ring](reports/custom-display-and-rgb-ring.md)
- [LED hardware mapping](reports/led-hardware-mapping.md)
- [Display and LED experiments](reports/display-and-leds.md)
- [Shell and Fastfetch](reports/shell-and-fastfetch.md)

### Research management

- [Research status and roadmap](reports/research-status-and-roadmap.md)
- [Experiments and open items](experiments/README.md)

## Repository structure

```text
.
├── README.md
├── assets/                 # SVG hardware and signal-flow diagrams
├── examples/               # Reference examples; not auto-installed
├── experiments/            # Experiment log and pending work
├── reports/                # Device-specific technical reports
├── scripts/                # Utility scripts
└── tools/                  # Supporting utilities
```

## Evidence policy

Every technical claim should be understood in one of four categories:

| Label | Meaning |
| --- | --- |
| **Observed** | Read directly from the tested device or its logs |
| **Public source** | Found in an upstream repository, schema or documentation |
| **Inferred** | A plausible interpretation that still needs direct confirmation |
| **Unknown** | Not established by available evidence |

A mapped library does not prove that a function is active. A string in a binary does not prove that a code path executes. A local configuration file does not necessarily reveal the effective runtime configuration. A successful command does not prove persistence after reboot.

## Safety and privacy

- Do not collect microphone audio as part of health diagnostics.
- Do not dump audio-bearing protobuf messages or payload fields.
- Do not extract account tokens, pairing secrets, private keys or session credentials.
- Do not guess undocumented function ABIs or invoke hidden controls.
- Do not modify firmware, OTA endpoints or server configuration as a diagnostic shortcut.
- Prefer read-only inspection and public source material.
- Do not publish private network addresses or device credentials.

## External references

- [Plum device profile](https://hackalice.me/devices/station-lite2/)
- [Quasar architecture](https://hackalice.me/internals/architecture/)
- [Voice path](https://hackalice.me/internals/voice/)
- [Sounds and startup chime](https://hackalice.me/recipes/sounds/)
- [YSE package manager](https://hackalice.me/packages/)
- [LED patterns](https://hackalice.me/recipes/led/)
- [Plum documentation repository](https://github.com/Thedamem/plum-doc)
- [Public Yandex source-tree index](https://github.com/ljvblfz/yandex_source_tree)
- [VQE tap reference project](https://github.com/rison1337/Alisa-ChatGPT-voice-assistant/tree/v0.3.7)

---

<sub>Research notes for one test unit. Hardware revisions and firmware releases may differ. Last consolidated review: 2026-12-15.</sub>
