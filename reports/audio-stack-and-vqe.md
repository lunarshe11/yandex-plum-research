# Audio Stack, ALSA Routing and VQE

## Executive summary

The tested Plum unit uses an Amlogic AXG audio platform with an ALSA capture topology that exposes microphone channels and a speaker-reference channel. Quasar configures a dual-microphone VQE profile. Logs expose the selected profile and analyzer parameters, but do not expose a trustworthy per-microphone health score in the material inspected so far.

## Hardware and ALSA observations

| Item | Observed value |
| --- | --- |
| ALSA card | `AML-AUGESOUND` |
| Capture interface | `TDM-B`, eight channels |
| Additional capture interface | `PDM-dummy` |
| Configured aggregate PCM | `multi_capture_raw` |
| Mic layout in VQE | `DUAL_D425` |
| Mic selection mode | `HEALTHIEST` |
| Beamforming | `NONE` |
| Multimic AEC | `INDEPENDENT` |

The configured channel map places microphone signals on channel 0 and channel 2, while channel 6 is hardware speaker feedback. The feedback channel must not be counted as a microphone.

## Signal path

```mermaid
flowchart LR
    A[Mic 0 / PDM0] --> D[ALSA multi_capture_raw]
    B[Mic 1 / PDM1] --> D
    C[Speaker feedback] --> D
    D --> E[Quasar VQE input]
    E --> F[Mic analysis and selection]
    F --> G[Noise reduction / AEC / AGC]
    G --> H[Speech pipeline]
    I[Speaker output] --> C
```

This is a conceptual path based on the observed channel map and VQE configuration. Exact internal buffer ownership and timing have not been reconstructed.

## VQE profile observed in logs

The Quasar log entry `Update dialog settings, new vqe info` reported:

- Preset: `plum_L05050F-007-6`
- Input sampling: 48 kHz
- Processing/output sampling: 16 kHz
- Frame size: 512 samples
- Default omni microphone index: 0
- Microphone switch threshold: 0.2
- Microphone switch delay: 0
- Speaker reference: hardware feedback, feedback ID 0, weight 1.0
- Microphone analyzer: RMS algorithm
- Analyzer alpha: 0.9
- Clipping threshold: 0.89
- Level threshold: 0.0000305176
- Near-zero ratio: 0.999
- Healthy floor: 0.6
- Silence RMS threshold: 0.001
- Attack chunks: 3
- Recovery chunks: 50
- History size: 35

These are configuration parameters, not measured health scores. The logs inspected did not reveal the live confidence array or the selected raw microphone index.

## Processing profiles

The normal call profile was configured with a TFLite/GTCRN neural noise reducer, speaker feedback, AGC and limiter. The baby-monitor/radio-monitor profile used a separate processing configuration with the neural reducer disabled and a WebRTC noise-reduction path. Do not assume both profiles share identical gain or microphone-selection behavior.

## Audio-level observations

Previously collected ALSA monitor statistics showed uneven levels between raw microphone channels and occasional near-maximum peaks. One recorded example reported average RMS values of 0.139 for `raw_mic_0` and 0.284 for `raw_mic_1`, with peak values near signed-16-bit maximum. These observations are not enough to isolate a defective microphone: gain, PDM timing, analog front-end, routing, codec behavior, clipping, and software processing remain possible contributors.

The AudioMonitor status snapshot showed no active incident and no bad chunks at that moment. This is a point-in-time monitor state, not a microphone-health certificate.

## Model assets

Observed files:

- `/system/vendor/quasar/vqe_models/noise_reducer/model_call.nnet`
- `/system/vendor/quasar/vqe_models/noise_reducer/model_call_meta.json`

The metadata identified model version `VQE-1982_2025_12_23_tuning_random_preset_nr_prod_like_ref_2`. The model file was not observed as an open file descriptor in the process snapshots reviewed. Its active in-memory use therefore remains unconfirmed.

## Diagnostic API clues

The installed `libyandex_evil.so` contains strings resembling:

- `YandexVqeC_GetMicHealthConfidences`
- `YandexVqeC_GetOmniMicIndex`
- `YandexVqeC_Config_GetMicsCount`

These strings suggest internal APIs for microphone health and selection. They were not found as exported dynamic symbols in the inspected library. Do not guess their ABI or attempt to call them from an external program.

## Current conclusion

The unit has a configured dual-microphone VQE path with health-based selection. Existing logs and ALSA metrics show enough asymmetry to justify further diagnosis, but not enough evidence to declare a particular microphone physically broken.

## References

- [Plum device profile](https://hackalice.me/devices/station-lite2/)
- [Voice path notes](https://hackalice.me/internals/voice/)
- [Public Yandex source-tree index](https://github.com/ljvblfz/yandex_source_tree)
- [VQE tap reference project, tag v0.3.7](https://github.com/rison1337/Alisa-ChatGPT-voice-assistant/tree/v0.3.7)
