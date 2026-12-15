# Quasar Runtime Architecture

> Scope: observed Yandex Station Lite 2 / Plum EVT2 unit. This report distinguishes live-device observations from conclusions inferred from public symbols or documentation.

## Executive summary

The device runs a Buildroot-based Linux userspace with a Quasar runtime split across a launcher and several independently running daemons. The main observed processes included `platformd`, `mediad`, `updatesd`, `telemetry`, and `fluent-bitd`. This is a process-level observation from the tested firmware, not a guarantee that every firmware release uses the same process set.

## Observed process model

| Component | Observed responsibility | Confidence |
| --- | --- | --- |
| `quasar_launcher2` | Starts the Quasar service set | Direct process/config observation |
| `platformd` | Platform and Alice capability path; voice-command and microphone-state handling | Logs and process inspection |
| `mediad` | Media playback and GStreamer/ALSA path | Process and audio-routing inspection |
| `updatesd` | Update-related daemon | Process inventory; internals not fully mapped |
| `telemetry` | Event collection/forwarding path | Process inventory and public architecture clues |
| `fluent-bitd` | Log forwarding/collection | Process inventory |

Useful firmware paths observed:

- Launcher configuration: `/system/vendor/quasar/launch.json`
- Startup scripts: `/system/vendor/quasar/run.sh`, `/system/vendor/quasar/onboot.sh`
- Main executable: `/system/vendor/quasar/maind`
- Daemon logs: `/bkupgrade/data/quasar/daemons_logs/`
- VQE model directory: `/system/vendor/quasar/vqe_models/noise_reducer/`

## Simplified service map

```mermaid
flowchart TD
    A[quasar_launcher2] --> B[platformd]
    A --> C[mediad]
    A --> D[updatesd]
    A --> E[telemetry]
    A --> F[fluent-bitd]
    B --> G[Voice / Alice capabilities]
    B --> H[Microphone state and VQE integration]
    C --> I[GStreamer / ALSA playback]
    H --> J[Audio capture and speech processing]
    I --> K[Speaker output]
    E --> L[Telemetry transport]
    F --> M[Log pipeline]
```

The diagram is a functional summary, not a complete IPC graph. Exact IPC endpoints and all service dependencies have not been established.

## Audio ownership boundaries

The live inspection found the ALSA sound card `AML-AUGESOUND`, an eight-channel `TDM-B` capture path, and a `PDM-dummy` capture interface. The configured `multi_capture_raw` route maps microphone and feedback channels; `raw_spk_0` is a speaker-reference/feedback channel, not an additional physical microphone.

The voice path and media playback path are distinct concerns. `platformd` and `mediad` both mapped selected Yandex audio libraries during inspection, but mapped libraries alone do not prove which internal functions are active.

## Telemetry and logs

Quasar exposes separate telemetry and logging paths. Public architecture material describes local event handling and telemetry batching; the live unit also had a dedicated telemetry process and Fluent Bit process. No detector-specific event was identified in the public telemetry allowlist reviewed during this investigation.

Do not equate absence from a log file with absence of runtime activity. The observed logging configuration used a handler backend, and the configured temporary log path was not present at the time of inspection.

## Unknowns

- Complete IPC graph between daemons.
- Exact server-side event allowlist for this firmware.
- Which VQE routines are active at each runtime profile.
- Whether process topology changes across firmware updates.

## References

- [Quasar architecture notes](https://hackalice.me/internals/architecture/)
- [Plum device profile](https://hackalice.me/devices/station-lite2/)
- [Public Yandex source-tree index](https://github.com/ljvblfz/yandex_source_tree)
