# Research Status and Next Steps

_Last consolidated: 15 December 2026_

## Project scope

This repository documents one rooted Yandex Station Lite 2 / Plum EVT2 unit. It combines live-device observations, public source research, configuration analysis, and reversible user customizations. Findings must not be generalized to all Lite 2 hardware or firmware without comparison.

## Confirmed device baseline

| Property | Observation |
| --- | --- |
| Platform | Yandex Plum EVT2 |
| SoC family | Amlogic AXG |
| Architecture | AArch64 |
| Userspace | Buildroot 2020.02.1 |
| Kernel | Linux 4.9.113 |
| CPU | Four cores, up to 1.20 GHz |
| Memory | Approximately 237.78 MiB |
| Hostname observed | `AliceUwU` |
| Bluetooth name observed | `AliceUwU-BT` |
| Root filesystem | UBIFS, normally read-only after boot |
| Persistent data | `/bkupgrade/data` |

Firmware observed in the repository's baseline notes: `0.376.1.33.4897198758.20261127.140.EXP`.

## Firmware compatibility fingerprints

The installed files differ from the hashes pinned by the public VQE tap project:

| File | Device SHA-256 | Public project pinned SHA-256 |
| --- | --- | --- |
| `maind` | `1435e46287b3c865e3beffdd3559af468b554e64bfef71df99cf3415be8624ef` | `7d431541e2737a94f8499953204dbb1306877e0cf7d36170c4b1a9e19974ba14` |
| `libyandex_evil.so` | `9b64c52f75b30824f37cc1f41a9f0b5a2f1e354c37f834688bd9b4039d3f314e` | `fa7ad1544fe9ddfccedcf15acc031768345b0b8c7333bc1c0b47bc476dd4152f` |

The mismatch means ABI compatibility is unverified. Do not deploy the reference tap binary or preload libraries based only on matching symbol strings.

## Research coverage

| Area | Status | Main limitation |
| --- | --- | --- |
| Hardware and board peripherals | Documented | Some IC identifications remain based on exposed sysfs/I2C observations |
| Linux and Quasar process model | Documented | Full IPC graph not reconstructed |
| ALSA audio routing | Documented | No full electrical schematic |
| VQE configuration | Partially documented | No live per-mic confidence values |
| BrokenMicDetector | Partially documented | Effective runtime config unknown |
| Quasar protobuf | Schema lead found | Firmware schema-version match not established |
| OTA metadata | Documented cautiously | Mirror availability and manifest authenticity not verified |
| Display, LEDs and clock | Documented | Some changes require reboot verification |
| Bluetooth | Documented | Hardware revision differences remain possible |

## Priority questions

1. Can a supported, metadata-only interface expose VQE health confidences and selected microphone index?
2. What is the effective Plum runtime value of `sendAudioData`, without reading or collecting audio?
3. Which public Quasar schema revision matches the installed firmware?
4. Can detector verdict/RMS metadata be observed in existing telemetry without subscribing to audio-bearing messages?
5. Which audio-level anomalies reproduce across profiles and reboot sessions?

## Safe research rules

- Prefer read-only inspection and public source material.
- Never capture or upload microphone audio for a health check.
- Never dump protobuf payloads that may contain audio.
- Never guess an undocumented function ABI or invoke hidden controls.
- Never extract credentials, tokens, pairing secrets, or TLS session data.
- Never modify OTA endpoints, update payloads, or firmware as part of diagnosis.
- Mark every finding as direct observation, public-source evidence, inference, or unknown.

## Primary references

- [Plum device profile](https://hackalice.me/devices/station-lite2/)
- [Quasar architecture notes](https://hackalice.me/internals/architecture/)
- [Voice path notes](https://hackalice.me/internals/voice/)
- [Plum documentation repository](https://github.com/Thedamem/plum-doc)
- [Public Yandex source-tree index](https://github.com/ljvblfz/yandex_source_tree)
- [VQE tap reference project, v0.3.7](https://github.com/rison1337/Alisa-ChatGPT-voice-assistant/tree/v0.3.7)
