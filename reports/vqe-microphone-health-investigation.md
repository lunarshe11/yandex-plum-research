# VQE and microphone health investigation

**Target:** Yandex Station Lite 2 / Plum EVT2  
**Firmware observed:** `0.376.1.33.4897198758.20261127.140.EXP`  
**Investigation date:** 15 December 2026  
**Scope:** read-only inspection of Quasar logs, ALSA diagnostics profile, VQE runtime configuration, and previously inspected kernel/Device Tree metadata.

## Summary

The active VQE configuration is not merely inferred from binary strings: `platformd` logged the full runtime configuration while updating dialog settings. The selected preset is `plum_L05050F-007-6`, the VQE type is `yandex`, the microphone setup is `DUAL_D425`, and microphone selection mode is `HEALTHIEST`.

The logs also contain repeated `NoSpeechDetectedError` recognition failures. ALSA diagnostics recorded clipping on `raw_mic_1` in two observed reporting windows. These findings support an input-path or signal-quality problem, but do not identify a failed physical microphone or prove whether the cause is hardware, routing, power, codec, or processing.

No device settings were changed during this investigation.

## Runtime VQE configuration

Source: `/bkupgrade/data/quasar/daemons_logs/maind.log`, the `Update dialog settings, new vqe info` event.

| Parameter | Observed value |
| --- | --- |
| VQE type | `yandex` |
| Preset | `plum_L05050F-007-6` |
| Microphone layout | `DUAL_D425` |
| Microphone selection | `HEALTHIEST` |
| Default omni microphone index | `0` |
| Microphone switch threshold | `0.2` |
| Microphone switch delay | `0` |
| Persistence chunks | `0` |
| Input sampling rate | 48,000 Hz |
| Processing sampling rate | 16,000 Hz |
| Output sampling rate | 16,000 Hz |
| Processing frame | 512 samples |
| Speaker reference | hardware feedback, feedback ID `0`, weight `1.0` |
| Beamforming mode | `NONE` |
| Multimic AEC mode | `INDEPENDENT` |

### Microphone health analyzer

The runtime `micAnalyzerConfig` contains:

| Parameter | Value | Meaning / caution |
| --- | ---: | --- |
| Algorithm | `RMS` | RMS-based signal analysis |
| Alpha | 0.9 | History smoothing coefficient |
| Clipping threshold | 0.89 | Configured clipping threshold |
| Level threshold | 0.0000305176 | Configured low-level threshold |
| Near-zero ratio | 0.999 | Near-zero detection ratio |
| Healthy floor | 0.6 | Health scoring parameter |
| Silence RMS threshold | 0.001 | Silence threshold |
| Attack chunks | 3 | Chunks before fault detection |
| Recovery chunks | 50 | Chunks used for recovery |
| History size | 35 | Analyzer history length |
| Minimum sure median | 0.00213623 | Confidence threshold |
| Minimum sure max correlation | 0.3 | Confidence threshold |

These are configuration values, not a report of the current health score. The log excerpt does not expose per-microphone health confidence values or the selected microphone index at runtime.

## Call processing profiles

The same configuration distinguishes baby-monitor and regular-call processing.

### Regular calls

- Neural noise reducer enabled.
- Uses speaker feedback.
- Neural reducer type: `TFLITE`.
- Preprocessor and model: `GTCRN`.
- AGC enabled, with a limiter enabled.
- The regular-call profile sets `hardClip: true`.

### Baby monitor

- Neural noise reducer disabled; type is `DUMMY`.
- Feedback use disabled.
- WebRTC noise reduction enabled at the configured `k12dB` level.
- AGC disabled in this VQE profile.
- Separate WebRTC AGC/pre-amplifier settings are present in the configuration.

This means the baby-monitor path and ordinary calls do not use identical noise-reduction chains. A symptom heard in one mode should not automatically be attributed to the other mode.

## ALSA capture observations

Source: `/bkupgrade/data/quasar/daemons_logs/alsa-audio-monitord.log` and `/etc/alsa-audio-diagnostics/devices/plum.json`.

The Plum diagnostics profile identifies the capture channels as:

| ALSA index | Name | Role |
| ---: | --- | --- |
| 0 | `raw_mic_0` | microphone |
| 1 | `raw_mic_1` | microphone |
| 2 | `raw_spk_0` | speaker feedback |

The speaker reference channel is explicitly classified as `feedback`, not as a physical microphone.

Observed 60-second reporting windows include:

| Channel | Chunks | Average RMS | Max peak | Clipped chunks |
| --- | ---: | ---: | ---: | ---: |
| `raw_mic_0` | 19 | 0.13907 | 32765 | 0 |
| `raw_mic_1` | 19 | 0.28360 | 32768 | 2 |
| `raw_spk_0` | 19 | 0.0000305 | 1 | 0 |
| `raw_mic_0` | 71 | 0.04048 | 32765 | 0 |
| `raw_mic_1` | 71 | 0.08149 | 32768 | 2 |
| `raw_spk_0` | 71 | 0.0000305 | 1 | 0 |

The diagnostic stream uses 48 kHz, signed 16-bit samples, and 1,536-frame chunks. Some other reporting windows contain zero capture chunks because capture was not active during those intervals; zero chunks in such a window are not evidence of a silent or failed microphone.

The repeated maximum peak of 32768 and nonzero clipped-chunk count on `raw_mic_1` are consistent with clipping in the captured stream. `raw_mic_0` also approaches the signed 16-bit ceiling but had no clipped chunks in these particular reports. RMS values vary significantly between windows, so they should not be treated as a calibrated sensitivity measurement.

## Recognition errors

The same `maind.log` contains multiple SDK events:

- `onRecognitionError ... NoSpeechDetectedError`
- `onRequestError ... ErrorNoSpeechDetected`

These establish that the recognition pipeline reported no detected speech during those requests. They do not establish why speech was not detected.

## Audio hardware context

Previously inspected system metadata showed:

- ALSA sound card: `AML-AUGESOUND`.
- PDM capture interface configured for 48 kHz, 16-bit, 8-channel capture.
- PDM channel mask: `0xff`.
- PDM oversampling ratio: 64.
- FS2105 codec path configured for 48 kHz, 16-bit, 2-channel operation.
- Device Tree PDM node status: `okay`.
- PDM filter mode: `1`.

A Device Tree status of `okay` confirms that the node is enabled in the tree; it does not prove that the physical microphones, analog front-end, clocking, or capture signal are healthy.

## Interpretation

The strongest evidence currently available is:

1. Quasar loads a concrete two-microphone VQE setup and uses the `HEALTHIEST` selection strategy.
2. The microphone analyzer is configured to detect clipping and low-level input, with separate attack and recovery windows.
3. ALSA monitoring recorded clipping on `raw_mic_1` in multiple active-capture windows.
4. Recognition requests have returned `NoSpeechDetectedError`.
5. The speaker reference is a separate feedback channel, not an additional microphone.

The data does **not** yet establish whether the underlying fault is in a microphone capsule, microphone bias/power, PDM wiring or clock, codec/front-end, channel mapping, or software processing. It also does not show the actual VQE health scores or which microphone was selected for each request.

## Next read-only research targets

- Find a log or diagnostic interface that exposes per-microphone health confidence and the selected omni microphone index.
- Correlate ALSA capture windows with VQE health transitions and recognition failures.
- Compare channel behavior only during known active capture periods.
- Inspect the source of the runtime preset/config delivery without patching proprietary binaries or changing live audio controls.

## Safety and change log

- Inspection only: no ALSA mixer controls changed.
- No PDM registers, clock settings, microphone routing, or VQE parameters changed.
- No Quasar daemon was restarted.
- No firmware or proprietary model binary is included in this repository.

## Additional runtime inspection (15 December 2026)

A second read-only inspection checked the VQE log destination, model directory, process mappings, and open file descriptors.

### VQE logging backend

The runtime configuration contains:

- `loggingConfig.logBackend: HANDLER`
- `loggingConfig.logLevel: INFO`
- `loggingConfig.filePath: /tmp/yvqe.log`

At inspection time, `/tmp/yvqe.log` did not exist. Because the selected backend is `HANDLER`, the configured file path should not be assumed to be the active output destination. The available evidence is consistent with VQE messages being routed through the Quasar logging handler. This does not establish whether a file backend can be selected in another runtime profile.

### Model and library inventory

The VQE model directory contains:

| File | Size |
| --- | ---: |
| `/system/vendor/quasar/vqe_models/noise_reducer/model_call.nnet` | 341,408 bytes |
| `/system/vendor/quasar/vqe_models/noise_reducer/model_call_meta.json` | 78 bytes |

The metadata identifies the model version as:

```text
VQE-1982_2025_12_23_tuning_random_preset_nr_prod_like_ref_2
```

SHA-256 values observed on the device:

| File | SHA-256 |
| --- | --- |
| `model_call.nnet` | `7b0a01e17194a1fe824d41b815830342a8a001dfe86c464bf4c08325a00a7d0f` |
| `model_call_meta.json` | `ca0b84854298b98d6a26616e36f711af1fab9c8599af4585061f4c84b5c6e616` |

These hashes identify the inspected files; they do not establish provenance or compatibility with other firmware builds.

### Loaded libraries and process evidence

The `platformd` process (PID observed as `3415`) and `mediad` (PID observed as `2318`) both mapped:

- `/system/vendor/quasar/libs/libyandex_evil.so`
- `/system/vendor/quasar/libs/libtflite.so`
- `/usr/lib/alsa-lib/libasound_module_pcm_audio_metrics.so`

This confirms that these shared libraries were mapped into both processes at inspection time. It does not by itself prove which VQE routines were active or which model was executing.

The inspected `platformd` file descriptors included the spotter recognizer and two spotter-related TFLite models under Quasar data. These are speech-spotter assets and should not be confused with the separate `noise_reducer/model_call.nnet` VQE asset.

No mapping or open file descriptor for `model_call.nnet` was observed in the inspected process snapshots. The model may be loaded through another mechanism, read and closed after initialization, or not loaded in that process snapshot. Therefore its active in-memory use remains **unconfirmed**.

### Updated interpretation

The system clearly contains a dedicated VQE noise-reduction model and maps the expected inference and vendor libraries into Quasar processes. The available process snapshot does not prove that the specific `.nnet` model was active at that moment. Further confirmation would require VQE-specific runtime diagnostics or a controlled observation of model loading, neither of which was performed here.


## Audio input channel graph and VQE observability (15 December 2026)

The rotated Quasar log `maind.log.1` contains the startup event from `audio_input_configurer.cpp`:

```text
Required channels:
  vqe_main:1
  vqe_bnr:1
  main_mic_sync:1

Produced channels:
  vqe_main:1
  vqe_gain:1
  vqe_bnr:1
  raw_mic:2
  main_mic_sync:1
  feedback:1
```

The same startup sequence connects activation and counteractivation spotter models to `vqe_main`, `vqe_bnr`, and `main_mic_sync`. This confirms that the two raw microphone channels are represented as a two-channel input stream in the audio pipeline, while the speaker reference remains a separate `feedback` stream.

This is a channel graph, not a physical wiring diagram: it does not identify which capsule or PDM input corresponds to each internal channel without a verified mapping.

### Health telemetry search result

A targeted search of the current and rotated Quasar daemon logs and `/tmp` found no emitted instances of:

- `Microphone health confidences`
- `Switched YandexVqe omni microphone index`
- `HEALTHIEST_PERSISTENTLY`
- explicit per-microphone health confidence values
- explicit selected omni microphone index updates

The VQE library contains strings for `YandexVqeC_GetMicHealthConfidences`, `YandexVqeC_GetOmniMicIndex`, and the healthiest-microphone chooser implementation. Their presence confirms that the library has corresponding API/implementation names, but does not show that Quasar exposes those values through a shell command or logs them at INFO level.

The runtime configuration has `micChoosingConfig.mode: HEALTHIEST` and an empty `safetyMicChoosingConfigs` array. The lack of health telemetry in the available logs means the active chooser's decisions cannot currently be reconstructed from these log files.

### Communication-mode gain distinction

The same full VQE configuration has different gain and processing values by communication state:

| Profile | Omni channel gain coefficient | Neural reducer | AGC |
| --- | ---: | --- | --- |
| `babyMonitorConfig` | 1.0 | disabled | disabled in VQE AGC |
| `regularCallConfig` | 1.0 | enabled, TFLite / GTCRN | enabled |
| `noCommunicationConfig` | 50.0 | disabled | disabled |

The `50.0` value belongs to the no-communication profile, not the regular-call or baby-monitor profile. It must not be interpreted as a live microphone hardware gain setting. No profile or gain value was changed.

### Updated conclusion

The audio pipeline exposes two raw microphone channels to VQE and separate processed streams for wake-word/recognition consumers. The VQE library contains microphone-health and microphone-selection functionality, but the currently available Quasar logs do not expose its live scores or selection decisions. Further useful evidence would need to come from an existing supported diagnostic endpoint or a vendor-provided debug build; this investigation did not modify the binary, enable hidden interfaces, or change live audio settings.

## Built-in broken-microphone detector discovery (15 December 2026)

A read-only string inspection of the device's current `/system/vendor/quasar/maind` found a built-in `BrokenMicDetector` component. Related strings include:

- `createBrokenMicDetector`
- `Start BrokenMicDetector forced run`
- `Stop BrokenMicDetector forced run`
- `Reset BrokenMicDetector to default settings`
- `Update BrokenMicDetector config:`
- `Enable broken mic detector with config:`
- `Disable BrokenMicDetector`
- `Sending broken mic detected event`
- `Sending broken mic not detected event`
- `Fail to send broken mic detector audio data`
- `micRms`, `raw_mic_0` through `raw_mic_3`

This is a distinct built-in detector path from the VQE chooser's `GetMicHealthConfidences` API. It appears to support forced detection runs and emits detected/not-detected events. The inspected text does not reveal the command/API used to invoke it, its current configuration, or whether the relevant event is exposed through a supported diagnostic interface.

No matching detector configuration was found by a narrow read-only text search of `/system/vendor/quasar` and `/bkupgrade/data/quasar`. No detector was started, stopped, reset, or reconfigured.

### Practical status

There are now two separate candidate diagnostic mechanisms:

1. VQE per-microphone health confidence and selected omni-microphone index, whose names exist in `libyandex_evil.so`, but whose live values are not present in the logs.
2. Quasar's `BrokenMicDetector`, whose control and event strings exist in `maind`, but whose invocation interface and current state remain unverified.

The second path is the more promising next read-only investigation because it is explicitly designed to report broken-microphone detection events. The next step should be identifying its existing capability/configuration wiring from shipped metadata or logs, without triggering a forced run or changing microphone state.


## Built-in ALSA diagnostics and BrokenMicDetector follow-up (15 December 2026)

A read-only inspection of the shipped diagnostic configuration found a separate ALSA stream monitor:

- Daemon: `/usr/bin/alsa-audio-monitord`
- Init script: `/etc/init.d/S47alsa-audio-monitor`
- Runtime thresholds: `/etc/alsa-audio-diagnostics.conf`
- Plum channel profile: `/etc/alsa-audio-diagnostics/devices/plum.json`

The Plum profile labels capture channel 0 as `raw_mic_0`, channel 1 as `raw_mic_1`, and channel 2 as `raw_spk_0` with role `feedback`. It also defines stereo playback channels. This confirms that the built-in ALSA monitor is configured to distinguish the two microphones from the speaker-reference channel. Its thresholds cover playback/feedback activity, incident and recovery durations, history, and reporting period; they are not VQE health-confidence values.

The init script starts the monitor with the Plum profile and runtime configuration. No separate `vqe-diagnostics`, `yandex-vqe-dump`, or similarly named command was found in the standard command paths inspected.

A focused search of current and rotated Quasar logs plus the usual temporary/log directories found no `BrokenMicDetector` messages, no broken-mic detected/not-detected events, and no `micRms` event records. A narrow search of shipped Quasar and system metadata also found no matching standalone detector configuration file. The binary contains strings for start/stop forced detection, config updates, enable/disable, and detected/not-detected events, but the control transport and configuration source remain unidentified.

### Updated diagnostic conclusion

There are at least two distinct diagnostic layers:

1. ALSA audio monitor: configured and running as a stream-level monitor, with separate raw microphone and speaker-feedback channel labels. It can provide signal/activity evidence, but it does not expose VQE's internal health-confidence array.
2. Quasar BrokenMicDetector: implementation strings indicate a detector with forced-run controls and event reporting, but no current event evidence or supported invocation interface was found.

The VQE library also contains `YandexVqeC_GetMicHealthConfidences` and `YandexVqeC_GetOmniMicIndex`, but their exported runtime values remain unavailable. No hidden command was invoked, no detector run was triggered, and no configuration, microphone state, ALSA control, or service was changed.

The next safe avenue would be to inspect the documented D-Bus policy/interface for the already-running ALSA diagnostics service and any vendor capability metadata, rather than calling undocumented detector controls or directly invoking internal VQE functions.


## ALSA AudioMonitor D-Bus interface (15 December 2026)

The system D-Bus policy identifies the service as `org.yandex.AudioMonitor`, with object path `/org/yandex/AudioMonitor` and interface `org.yandex.AudioMonitor1`. The shipped client `/usr/bin/alsa-audio-monitorctl` exposes these commands:

- `status` → D-Bus method `GetStatus` (read-only)
- `clear` → `ClearFault`
- `zero` → `SetFault`
- `zero-chunks` → `SetFaultChunks`

The last two commands are explicitly fault-injection controls. They were not invoked. The `clear` operation was also not invoked.

A read-only `status` request returned:

- `incidentActive: false`
- `playbackActive: false`
- `badChunks: 0`
- `recoveryChunks: 0`
- `faultMode: 0`
- `faultChannelMask: 0`
- `faultInjectionId: 0`

The service's standard D-Bus Introspectable method returned an empty node, so it does not publish an introspection description. The client binary nevertheless reveals the exact method names above.

### Interpretation and limits

The monitor's current state reports no active incident and no active fault injection. This is a stream-monitor status, not proof that either microphone is healthy. It does not expose VQE's per-microphone health-confidence values or the selected VQE omni-microphone index.

The monitor's `status` method is a safe read-only diagnostic endpoint. The remaining client commands include explicit fault-injection operations and must not be used as ordinary microphone tests. No fault was injected, no state was cleared, and no service or audio setting was changed.


## VQE telemetry API inventory (15 December 2026)

A further read-only string inventory of `/system/vendor/quasar/libs/libyandex_evil.so` identified a broader VQE C API surface than the two microphone getters found earlier. Relevant exported-name strings include:

- `YandexVqeC_DspClient_GetRuntimeStatus`
- `YandexVqeC_DspClient_PullSingleTelemetryEvent`
- `YandexVqeC_GetMicHealthConfidences`
- `YandexVqeC_GetOmniMicIndex`
- `YandexVqeC_GetMicSpeakShift`
- `YandexVqeC_GetDegradationModeSwitchHistory`
- `YandexVqeC_IsDegradationModeEnabled`
- `YandexVqeC_SmartEqualizer_GetMicAndFeedbackRms`
- `YandexVqeC_SmartEqualizer_OnOmniMicChange`

Additional adjacent strings include `averageHealthConfidence`, `defaultOmniMicIndex`, `omniMicId`, and `omniMicWhitelist`. These names suggest the library has runtime-status and telemetry mechanisms in addition to the direct microphone-health getters. They do not establish which events are currently emitted or what the function signatures and ownership/lifetime rules are.

No matching VQE diagnostic D-Bus service was present in the system bus name list. The only audio-specific service found was `org.yandex.AudioMonitor`; Quasar itself owns `ru.yandex.quasar`. The Quasar binary contains a proxy type for `org.yandex.AudioMonitor1`, confirming it consumes the ALSA monitor service, but no VQE health getters were found as D-Bus methods.

### Safe-access boundary

The function-name inventory is not sufficient to call the VQE API safely. Its C ABI signatures, object lifetime requirements, thread-affinity rules, and whether the active VQE instance can be accessed without interfering with audio processing remain unknown. No functions were called and no process memory was modified.

The most promising next step is to identify the vendor's exact header/debug symbols or an existing Quasar telemetry export that consumes `DspClient_PullSingleTelemetryEvent`. Until those are found, direct invocation or runtime injection would be speculative and is not justified.


## Header/debug-symbol search (15 December 2026)

A targeted read-only search across `/system`, `/usr`, `/opt`, and `/bkupgrade/data/quasar` found no VQE C/C++ headers, VQE-specific debug-symbol files, or separate microphone-health diagnostic package. The only VQE-related files found by the filename search were the active noise-reducer model and its metadata under `/system/vendor/quasar/vqe_models/noise_reducer/`.

A search of the retained Quasar daemon logs and `/tmp` found no references to `PullSingleTelemetryEvent`, `GetRuntimeStatus`, `averageHealthConfidence`, `GetMicHealthConfidences`, `omniMicIndex`, or degradation-mode history. Thus there is currently no on-device evidence that these internal telemetry values are being exported to the existing logs.

### Conclusion

The on-device filesystem does not contain the headers or debug artifacts needed to establish a safe ABI for the VQE telemetry functions. The function names alone are insufficient to construct a reliable caller. The safe investigation path is now limited to obtaining the matching vendor SDK/debug package or locating an officially supported diagnostic interface; guessed calls into the live audio process are not appropriate.


## Exported VQE output-channel API and firmware comparison (15 December 2026)

A public reverse-engineering reference for Lite 2 / Plum documents a working processed-audio tap through the exported symbol `YandexVqeC_GetOutputChannelData`. The reference implementation calls the original function, then copies only `kind == 6`, `index == 0` (the processed mono `vqe_0` output). It describes the returned samples as normalized float32 and the Plum output as mono 16 kHz. The implementation is in the public `vqe_tap.c` source at the Alisa-ChatGPT-voice-assistant v0.3.7 tag:
https://github.com/rison1337/Alisa-ChatGPT-voice-assistant/blob/v0.3.7/engines/bridge/station/vqe_tap.c

The associated documentation says this ABI was checked against a specific Lite 2 library, firmware `0.369.1.50.4794654278.20261021.133`, and explicitly warns that the channel types and binary interface are undocumented by the vendor. This provides a concrete reference ABI for that pinned build, not a blanket compatibility guarantee for other Plum firmware.

### Local binary identity

Read-only SHA-256 checks on this device returned:

- `/system/vendor/quasar/maind`: `1435e46287b3c865e3beffdd3559af468b554e64bfef71df99cf3415be8624ef`
- `/system/vendor/quasar/libs/libyandex_evil.so`: `9b64c52f75b30824f37cc1f41a9f0b5a2f1e354c37f834688bd9b4039d3f314e`

The library contains the string `YandexVqeC_GetOutputChannelData`, but its hash does not match the pinned Lite 2 library cited by the public bridge documentation. Therefore the existence of the symbol is confirmed locally, while the exact ABI compatibility of this device's build remains unverified. A search of the public Alisa-ChatGPT-voice-assistant repository did not find this local library hash.

### What this does and does not solve

This identifies a concrete route to observe the *processed VQE output* without guessing the function name. It does not expose per-microphone health confidence, nor prove which raw microphone VQE selected. A short, consented signal-quality measurement of `vqe_0` could help distinguish a dead/quiet processed path from a working one, but it would not replace per-mic health telemetry.

No tap, preload, profile change, service restart, or audio capture was performed on the device. Because the local library hash differs from the documented pinned build and the ABI is vendor-undocumented, the reference tap has not been installed or executed.


## Review of the public v0.3.7 VQE tap source (15 December 2026)

The source was reviewed directly at `engines/bridge/station/vqe_tap.c`. Correction to the earlier summary: the VQE function returns normalized float samples, but this tap does **not** forward float32. It converts the selected samples to signed 16-bit PCM (S16_LE), saturates values at the representable limits, maps NaN to zero, and sends short datagrams to a local Unix-domain socket. The source's startup diagnostic labels the stream `vqe_0`, type 6, index 0, 16 kHz, S16_LE.

This is a live processed-microphone audio tap, not a health-statistics query. It is opt-in through the `ALICE_CAPTURE_SOCKET` environment variable. The tap does not expose the per-microphone health confidence array or the selected raw microphone index. It therefore would not directly answer the original per-mic health question.

### Compatibility check against the public project's pinned Lite 2 build

The v0.3.7 firmware classifier lists this known Lite 2 pair:

- `maind`: `7d431541e2737a94f8499953204dbb1306877e0cf7d36170c4b1a9e19974ba14`
- `libyandex_evil.so`: `fa7ad1544fe9ddfccedcf15acc031768345b0b8c7333bc1c0b47bc476dd4152f`

The hashes measured on this device are different for both files:

- local `maind`: `1435e46287b3c865e3beffdd3559af468b554e64bfef71df99cf3415be8624ef`
- local `libyandex_evil.so`: `9b64c52f75b30824f37cc1f41a9f0b5a2f1e354c37f834688bd9b4039d3f314e`

The library contains the function-name string, but the firmware pair is not the public project's pinned Lite 2 build. The source's function prototype and symbol name are therefore not enough to certify ABI compatibility on this device. The public project's own firmware policy classifies an unlisted pair as unverified.

### Decision

Do not deploy or preload `vqe_tap.so` on this device based only on the matching symbol string. It would create a live microphone-audio stream, and the firmware ABI is unverified. No files, environment variables, launch profiles, processes, or audio settings were changed.

For the original goal, continue with passive signal-level diagnostics or obtain a matching vendor/debug interface for per-microphone health metrics. The VQE tap is not a substitute for those metrics.


## Complete Quasar D-Bus object-tree check (15 December 2026)

A read-only D-Bus enumeration found the system service names `ru.yandex.quasar` and `org.yandex.AudioMonitor`. Introspection of the Quasar service root returned only the standard D-Bus interfaces and one child path, `/ru`. Traversal of `/ru` and `/ru/yandex` led to `/ru/yandex/quasar`, whose only advertised child is `gatt`. No VQE, microphone-health, runtime-status, or telemetry object/interface is advertised in the Quasar object tree.

The separate `org.yandex.AudioMonitor` root still returns an empty introspection node. Its known client exposes only the previously documented status read plus state-changing clear/fault-injection commands.

### Result

There is no advertised D-Bus route to `MicHealthConfidences` or `OmniMicIndex` on this firmware. The supported read-only ALSA monitor status remains the only discoverable audio diagnostic endpoint. The remaining VQE telemetry functions are internal library APIs without a verified external ABI or D-Bus bridge. No method that changes state was called.


## Built-in BrokenMicDetector configuration on the current Plum device (15 December 2026)

A read-only inspection of the live `/system/vendor/quasar/quasar.cfg` confirms:

- `audiod.audioDevice.vqe.type = "yandex"`
- VQE preset is `plum`
- input rate is 48 kHz; output rate is 16 kHz
- `micChannels = 2`, `spkChannels = 1`
- main processed channel is `vqe_0`
- `brokenMicDetector.enabled = true`
- `audiosender.availableChannels` and `dumpingChannels` include `raw_mic_0`, `raw_mic_1`, `raw_spk_0`, `vqe_0`, and `vqe_bnr`

The same configuration contains no additional BrokenMicDetector thresholds or per-microphone health getter settings. A read-only search of the current Quasar config, daemon logs, and temporary logs found no detector event/config records. The detector is enabled in the stock config, but this inspection does not establish whether it has recently run or whether either microphone was classified as broken.

The community voice-pipeline documentation independently describes `brokenMicDetector` as monitoring microphone RMS, distinct from the VQE API's `GetMicHealthConfidences` and `GetOmniMicIndex`. This suggests two separate diagnostic layers: a detector based on raw-channel level and VQE's internal health/selection state. No public callable interface for the latter was found.

### Current conclusion

The device already has the built-in broken-microphone detector enabled and exposes both raw microphone channels to the internal audio sender, but no detector result is currently visible in the retained logs or through D-Bus. The best remaining evidence source is a supported Quasar diagnostic/event export for BrokenMicDetector; the VQE health getters still lack a verified ABI on this firmware. No detector was force-started, no settings were changed, and no audio was captured.


## Follow-up: audio sender runtime config and event routing (15 December 2026)

A further read-only check on the device found:

- The configured runtime path `${DATA}/data/audiosender.json` is absent at both checked data roots (`/bkupgrade/data/quasar/data/audiosender.json` and `/data/quasar/data/audiosender.json`). This does not prove the sender is inactive; it means no runtime override file was available at those paths.
- The stock `quasar.cfg` advertises `raw_mic_0`, `raw_mic_1`, `raw_spk_0`, `vqe_0`, and `vqe_bnr` as audio sender channels, and lists `vqe_0` / `vqe_bnr` as SpeechKit log channels.
- The telemetry event allowlist contains `audioDeviceStats` and `VqeOnDspRestarted`, but no named `BrokenMicDetector`, `brokenMic`, or `micRms` event was found in the inspected config.
- A search of retained Quasar daemon logs again found no `BrokenMicDetector`, broken-mic, or detector-send-failure records.

Public documentation of the Quasar telemetry architecture describes a general event pipeline from daemon roles through local IPC to the telemetry process, plus a separate Fluent Bit log pipeline. It does not document a BrokenMicDetector-specific event or establish that detector results are uploaded. The device's own config/log evidence likewise does not identify a detector-result destination.

### Updated conclusion

The detector is enabled, but there is currently no evidence that its result is exported through a named telemetry event, audio sender runtime override, D-Bus method, or retained log message. Do not infer that the detector is reporting healthy/unhealthy microphones. A supported vendor diagnostic interface or a firmware build with explicit detector-result logging is needed to read its verdict safely. No audio channel was opened, no audio was captured, no event was triggered, and no device setting was changed.


## Cross-check against independent public Quasar/VQE reverse engineering (15 December 2026)

A second public research repository, `celebeing/yastationd`, documents two distinct mechanisms relevant to microphone diagnostics:

1. **Quasar BrokenMicDetector.** Its recovered contract describes a channel-consistency watchdog based on RMS ratios between microphone channels, not an absolute noise-floor or calibration test. On the separately examined Orion board, the config contains `rmsRatioThreshold = 0.8`, `rmsRatioExceededCount = 25`, and `sendAudioData = false`. The authors explicitly note that the ratio direction, comparison baseline, RMS window, and temporal cadence are not recovered. These Orion values must not be assumed to apply to Plum.
2. **VQE health getters.** The public header declares:
   - `YandexVqeC_GetOmniMicIndex(Vqe *, int *)`
   - `YandexVqeC_GetMicHealthConfidences(Vqe *, const float **, size_t *)`

   The public research describes these as getters on an already-created VQE instance. It does not provide a supported external handle to the live VQE object in this Plum firmware.

The current Plum device's own `quasar.cfg` has only `"brokenMicDetector": { "enabled": true }`; it does not contain the Orion ratio/count/audio-report fields. Therefore the exact detector thresholds and whether diagnostic audio is enabled are unknown for this Plum build. Do not copy the Orion settings into Plum.

The public VQE header and reconstructed ABI are from a different reverse-engineered build. The device's measured hashes for `maind` and `libyandex_evil.so` differ from the separately documented pinned Lite2 pair. The header is useful evidence of API shape, but it does not validate calling convention, object layout, symbol visibility, or binary compatibility on this device. No caller was built or executed.

### Updated conclusion

The most concrete new finding is that BrokenMicDetector is a relative channel-consistency check, while VQE health confidences and selected omni index are separate runtime outputs. Plum's configuration confirms only that the detector is enabled; its actual threshold settings and verdict remain unavailable. A live VQE handle and a build-matched ABI are still missing, so no direct getter call is justified. No firmware files or settings were changed.


## Follow-up: telemetry pipeline cross-check (15 December 2026)

A further comparison with the public Quasar telemetry reverse-engineering notes clarifies an important distinction:

- Quasar has a general local-IPC event pipeline: daemon roles can send events to the `--telemetry` role, which batches selected events for AppMetrica/clickdaemon. Text logs use a separate Fluent Bit path.
- This architecture alone does **not** show that `BrokenMicDetector` emits an event. The public telemetry notes do not document a detector-specific event or payload.
- An independent reverse-engineering note for another board explicitly cautions that the detector's post-detection action and whether it emits a useful event are not recovered. That source also treats it as an RMS channel-consistency watchdog, not a standalone mic calibration or absolute-noise test.
- On this Plum build, the inspected event allowlist and retained logs still contain no detector-specific event or message. The Plum config exposes `enabled: true`, but not the Orion thresholds or a result-export setting.

### Result

There is no verified, supported read-only route to the live BrokenMicDetector verdict on this firmware. The existence of Quasar telemetry IPC is not evidence that the detector verdict enters that pipeline. The next valid route would require vendor-provided diagnostics or a firmware build that explicitly logs/exports the detector result. Do not infer mic health from the detector's enabled flag or from generic audio telemetry.

No device settings, services, or audio paths were changed during this cross-check.


## Follow-up: Quasar BrokenMicInfo protocol message (15 December 2026)

A public Quasar protobuf schema reveals a distinct protocol message that was not identified in the earlier telemetry/config searches:

- `QuasarMessage.TYPE_BROKEN_MIC_INFO` is assigned message type **112** and maps to `quasar.proto.BrokenMicInfo`.
- `BrokenMicInfo` contains repeated `AudioInput` records, repeated `rms_ratios`, an optional `detected` boolean, and an optional `first_setup` boolean.
- Each `AudioInput` record contains a required `audio_data` byte field, a required `doa_angle`, and optional `channel_name` / `vqe_type`.

This is a meaningful protocol-level lead: the schema has fields capable of carrying a detector verdict and RMS ratios. However, the schema alone does not establish that the on-device `BrokenMicDetector` populates this message, which process sends it, when it is emitted, or whether the current Plum firmware supports the same message version.

**Privacy/safety implication:** the message schema includes an audio payload field. Do not trigger, subscribe to, or capture this message as a shortcut to microphone health; that could collect microphone audio rather than just diagnostic metadata.

### Updated conclusion

A BrokenMicInfo protobuf exists in public Quasar protocol definitions, but no verified mapping from the live Plum detector to this message has been found. The message's `detected` and `rms_ratios` fields are promising metadata, while its `audio_data` field makes blind interception inappropriate. A vendor-supported metadata-only diagnostic path or confirmation from a build-matched source is still required. No device process, service, network channel, or audio path was touched.


## Follow-up: source-tree component inventory (15 December 2026)

A public Yandex source-tree file inventory lists two implementation files:
- `yandex_io/services/aliced/speechkit_facade/broken_mic_info_logger.cpp`
- `yandex_io/services/aliced/speechkit_facade/broken_mic_info_logger.h`

This establishes that a dedicated BrokenMicInfo logger component exists in the source tree, under `aliced/speechkit_facade`. The available public mirror exposes the file paths in its file-list index, but the implementation file itself could not be retrieved from the mirror. Exact trigger conditions, message construction, and transport therefore remain unverified.

Cross-checking the protobuf schema:
- `BrokenMicInfo.detected` and `rms_ratios` are metadata fields.
- `BrokenMicInfo.audio_inputs` contains `AudioInput` objects, whose schema requires an `audio_data` byte field and `doa_angle`; channel name and VQE type are optional.
- Consequently, the message schema is not metadata-only. Even if a consumer only needs the verdict and ratios, the protocol's audio-input submessage can carry audio. No claim is made that every emitted message populates it.

### Practical conclusion

There is a source-level lead for the sender component, but no confirmed metadata-only read interface and no verified on-device transport mapping for this Plum firmware. Do not subscribe to or intercept the message on the device. Further progress requires an accessible implementation source or a vendor-supported diagnostics endpoint that explicitly omits audio payloads. No device changes were made.


## Follow-up: Plum-specific configuration cross-check (15 December 2026)

A public Plum documentation repository identifies the device as Station Lite 2 / `plum` and documents its default `quasar.cfg`, but the published configuration analysis does not provide a verified `audiod.brokenMicDetector.sendAudioData` value. It also notes that server-synchronized configuration can override the firmware default. Therefore, a default `quasar.cfg` value alone would not necessarily establish the effective runtime setting.

Separate public Quasar dumps for other device families (including `yandexmicro` and Orion) explicitly set:
```json
{"enabled":true,"rmsRatioThreshold":0.8,"rmsRatioExceededCount":25,"sendAudioData":false}
```
This confirms that `sendAudioData` is a real configuration switch and that audio-free detector reporting is supported in at least those builds. It does **not** prove the same setting or semantics on the user's Plum firmware.

The source-tree repository search still returns only `yandex_io_file_list.txt` entries for `broken_mic_info_logger.cpp/.h`; fetching the implementation path returns 404. The component's implementation, exact payload policy, and runtime call path remain unavailable from the public mirror.

### Updated conclusion

- Metadata-only detector operation is plausible and supported by configs from other models.
- Effective Plum runtime value is unknown; no matching Plum dump or accessible implementation source confirms it.
- Do not infer the Plum setting from another model, and do not capture the protobuf message because its schema permits audio bytes.
- The next conclusive source would be the effective `audiod.brokenMicDetector` object after server config merge, or vendor implementation source. Neither was read from the device in this follow-up.


## On-device read-only check: Plum detector configuration (15 December 2026)

A narrow SSH inspection of the user's Plum device searched only the detector keys in the firmware config and candidate synchronized/user-config files. No audio streams, microphone buffers, or unrelated account data were read.

Observed:
- `/system/vendor/quasar/quasar.cfg` contains:
  ```json
  "brokenMicDetector": {
    "enabled": true
  }
  ```
- The local firmware config does not specify `sendAudioData`, `rmsRatioThreshold`, or `rmsRatioExceededCount`.
- The candidate persisted file `/data/quasar/data/user_config.dat` produced no matching key strings in a raw text search.
- The limited search under `/data/quasar` found no other candidate sync/config file containing either detector key.

### Interpretation

The local firmware default enables the detector, but does not disclose its audio-data policy or thresholds. The persisted user config search did not reveal a text override. This still does not establish the *effective runtime* value: server-synchronized configuration may be merged in memory or stored in a non-text/binary representation. Therefore `sendAudioData` remains unknown on this Plum device.

No files were changed, no services restarted, and no audio was captured. A safe metadata-only diagnostic endpoint has not been identified.


## On-device binary string cross-check: detector wiring (15 December 2026)

A read-only `strings` inspection of the installed `/system/vendor/quasar/maind` found additional symbols and diagnostic strings:
- `BrokenMicLogger::onAudioData(shared_ptr<NSpeechKit::CompositeSoundBuffer>)`
- `BrokenMicConfigHandler::subscribeOnConfig(ConfigCapability*)`
- `BrokenMicInfoLogger`
- `sendAudioData`, `rmsRatioThreshold`, `rmsRatioExceededCount`
- `Sending broken mic detected event` / `Sending broken mic not detected event`
- `Fail to send broken mic detector audio data`
- `TYPE_BROKEN_MIC_INFO`

This strengthens two architectural conclusions:
1. The detector/logger path receives audio-buffer callbacks internally (`CompositeSoundBuffer`); this is not a metadata-only subsystem at its input boundary.
2. A dedicated config handler subscribes to Quasar's `ConfigCapability`, so detector settings may be updated from the runtime configuration system after startup. This is consistent with server-synchronized configuration potentially overriding local defaults.

What this does **not** prove:
- It does not reveal the current effective value of `sendAudioData`.
- It does not prove that the logger serializes or transmits audio when the flag is false.
- It does not identify the exact config source/value at runtime, nor the transport destination.
- It does not justify calling forced-run controls or intercepting `TYPE_BROKEN_MIC_INFO`.

The existing Quasar logs contained no matching detector/config messages in the checked rotated files. No process memory was read, no audio was captured, and no device state was changed.
