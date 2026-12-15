# Public-source cross-check — 2026-12-15

This note adds a source-level cross-check to the device observations already recorded in this repository. It does not claim that public documentation describes the exact firmware image installed on this Plum EVT2 unit.

## Evidence classes

- **Device-observed**: measurements, files, configuration, and binary strings collected from the owner's Plum EVT2.
- **Public-source**: statements in publicly accessible repositories or documentation.
- **Inference**: a conclusion consistent with the evidence but not directly demonstrated.

## Findings

### Plum identity and platform-specific caveats

**Public-source:** The Yandex Station Extended device page identifies Station Lite 2 as `plum` and distinguishes it from the first-generation Lite platform. It also documents a dedicated Plum hardware/firmware path. The page is community documentation, not an official Yandex specification.

**Device-observed:** This unit reports Plum EVT2, Amlogic AXG-family hardware, AArch64, Buildroot userspace, and Linux 4.9.113.

**Inference:** Findings from first-generation Lite (`yandexmicro`) or Station 2 must not be silently generalized to Plum. A separate public research repository describes the original Lite as `yandexmicro`, with a different kernel and userspace architecture, reinforcing the need to keep model baselines separate.

### Quasar protobuf provenance

**Public-source:** The `v3rt3p/quasar-protos` repository describes its protocol files as extracted from Station 2 `maind`. It is a useful protocol reference, but its README does not establish that the exact same schema revision is used by this Plum firmware.

**Device-observed:** The Plum `maind` binary contains BrokenMicDetector-related strings and the local `quasar.cfg` includes `brokenMicDetector.enabled: true`.

**Inference:** A protobuf message or enum found in a Station 2-derived schema is a lead for analysis, not proof of wire compatibility or runtime behavior on Plum. The existing `TYPE_BROKEN_MIC_INFO` / `BrokenMicInfo` interpretation should remain marked as cross-model protocol evidence until matched to the installed Plum build.

### Audio paths and speaker reference

**Device-observed:** The unit's ALSA configuration maps an eight-channel capture interface and labels channels 0 and 2 as microphone inputs, while channel 6 is hardware feedback. The playback and feedback topology must therefore be distinguished from physical microphone channels.

**Public-source:** Community documentation for the Lite 2 describes its audio path at the device-family level, but does not independently validate the exact ALSA channel map observed on this EVT2 unit.

**Inference:** A speaker-feedback/reference channel is not evidence of an additional physical microphone. Any health report should preserve the distinction between physical capture channels, processed VQE output, and playback-reference data.

### Telemetry and configuration

**Public-source:** The Yandex Station Extended telemetry page describes event allowlists in `quasar.cfg` and separates AppMetrica-style diagnostic events from clickdaemon product events. This describes the documented community understanding of telemetry, not a complete guarantee about every firmware version or every server-side configuration.

**Device-observed:** The Plum binary contains a BrokenMicDetector config handler that subscribes to ConfigCapability. The device's local config enables the detector but does not expose the effective values for `sendAudioData`, `rmsRatioThreshold`, or `rmsRatioExceededCount` in the inspected text configuration. The inspected persisted text search did not establish the effective runtime values.

**Inference:** ConfigCapability subscription makes remote or dynamically supplied configuration plausible, but does not prove which server supplied it, its precedence, or the effective value of any particular setting. Do not describe `sendAudioData=false` as confirmed for this Plum unit.

### Privacy and safe diagnostics

The public schema lead includes an audio-data field in the BrokenMicInfo structure. That means the message format can represent audio payloads; it does not prove that this device sends them or that the detector is currently active.

For this project, safe diagnostics should remain metadata-only. Do not force detector runs, intercept protocol messages, dump audio-bearing payloads, or capture microphone streams to infer health. No verified Plum-specific metadata-only endpoint exposing per-microphone health confidence or the effective BrokenMicDetector configuration has been identified in this cross-check.

## Source index

1. Plum device-family documentation: https://hackalice.me/devices/station-lite2/
2. Plum platform documentation and model-specific caveats: https://github.com/Marker284/yandex-station-extended/blob/main/docs/start/retail-ca.md
3. Quasar protocol files (README says extracted from Station 2 `maind`): https://github.com/v3rt3p/quasar-protos
4. Community telemetry documentation: https://hackalice.me/internals/telemetry/
5. Separate first-generation Lite research dossier (different platform baseline): https://github.com/ilia-ershov/yandex-station-lite-research
6. Community Quasar Bridge notes with explicit Lite 2 / Plum compatibility caveats: https://github.com/Marker284/yandex-station-extended/blob/main/docs/recipes/llm.md

## Conclusions and unresolved questions

- Keep the existing Plum device observations as the primary evidence for this unit.
- Keep Station 2-derived protobuf material explicitly cross-model until matched against Plum firmware.
- Effective `sendAudioData` remains unknown for this unit.
- The ConfigCapability subscription is evidence of a configuration subscription path, not proof of a particular remote override.
- No safe, verified metadata-only method for reading effective BrokenMicDetector settings or per-mic confidence was found in this public-source pass.
- No device changes or audio capture were performed for this note.
