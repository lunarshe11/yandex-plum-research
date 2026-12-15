# Runtime Configuration, Synchronization and Privacy Boundaries

## Why this matters

The local firmware file is not necessarily the complete effective configuration. The installed Quasar binary includes a `BrokenMicConfigHandler` that subscribes to `ConfigCapability`. This means a detector setting observed in a static file should not automatically be treated as the value currently applied in memory.

## What was checked

Read-only checks on the tested Plum unit established:

- `/system/vendor/quasar/quasar.cfg` contains `brokenMicDetector.enabled: true`.
- The same local file did not provide `sendAudioData`, `rmsRatioThreshold`, or `rmsRatioExceededCount`.
- A raw text search of the candidate persisted user-config file did not find those keys.
- The checked rotated `maind.log` files did not contain matching detector/config update messages.
- The installed binary contains a config-subscription handler for the broken-microphone detector.

A raw text search cannot rule out a binary-encoded value, a server-provided value held only in memory, or a differently named configuration field.

## Configuration layers: working model

```mermaid
flowchart TD
    A[Firmware defaults: quasar.cfg] --> C[Quasar ConfigCapability]
    B[Server-synchronized config] --> C
    C --> D[Runtime detector configuration]
    D --> E[BrokenMicDetector / logger]
```

This is a working architectural model based on the config subscription string and the known local config. Exact merge precedence, serialization format, refresh timing, and persistence path have not been confirmed.

## Values that must not be conflated

| Value | Source | Status |
| --- | --- | --- |
| `enabled: true` | Local Plum `quasar.cfg` | Confirmed local default |
| `sendAudioData: false` | Public config for other Yandex models | Not confirmed for Plum |
| `rmsRatioThreshold: 0.8` | Public config for other Yandex models | Not confirmed for Plum |
| `rmsRatioExceededCount: 25` | Public config for other Yandex models | Not confirmed for Plum |
| Effective runtime config | ConfigCapability after synchronization | Unknown |

## Privacy boundaries

Do not inspect or export authentication tokens, OAuth credentials, pairing keys, private certificates, or session material to understand configuration synchronization. Do not intercept TLS traffic or redirect the device to an alternate configuration endpoint.

Do not capture microphone audio or extract `BrokenMicInfo.audio_inputs[].audio_data`. The presence of this field makes the protocol unsuitable as a presumed metadata-only diagnostic channel.

Safe follow-up research should use public schemas, source indexes, non-sensitive local configuration keys, and explicitly documented metadata-only APIs.

## References

- [Plum documentation repository](https://github.com/Thedamem/plum-doc)
- [Public Yandex source-tree index](https://github.com/ljvblfz/yandex_source_tree)
- [Quasar architecture notes](https://hackalice.me/internals/architecture/)
