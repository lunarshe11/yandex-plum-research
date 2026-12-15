# BrokenMicDetector and BrokenMicInfo Protocol

## Executive summary

The installed Quasar binary contains a dedicated `BrokenMicDetector` / `BrokenMicInfoLogger` path. The local firmware config enables the detector. A public Quasar protobuf schema defines `TYPE_BROKEN_MIC_INFO` (type 112) and a message with both metadata fields and optional audio payloads. The current effective runtime audio-data policy on this Plum firmware remains unknown.

## Direct observations on the tested device

The installed `/system/vendor/quasar/maind` contains strings including:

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
- `BrokenMicLogger::onAudioData(shared_ptr<NSpeechKit::CompositeSoundBuffer>)`
- `BrokenMicConfigHandler::subscribeOnConfig(ConfigCapability*)`

The local `/system/vendor/quasar/quasar.cfg` contains:

```json
"brokenMicDetector": {
  "enabled": true
}
```

No local values for `sendAudioData`, `rmsRatioThreshold`, or `rmsRatioExceededCount` were found in the inspected text configuration. The candidate persisted user-config file did not reveal those keys in a raw text search.

## Public protocol schema

The public Quasar schema describes:

| Field | Type | Meaning |
| --- | --- | --- |
| `QuasarMessage.TYPE_BROKEN_MIC_INFO` | enum value 112 | Message discriminator |
| `BrokenMicInfo.audio_inputs` | repeated `AudioInput` | Audio input records |
| `BrokenMicInfo.rms_ratios` | repeated double | RMS ratio values |
| `BrokenMicInfo.detected` | optional bool | Detector verdict |
| `BrokenMicInfo.first_setup` | optional bool | Setup-related flag |
| `AudioInput.audio_data` | required bytes | Audio payload |
| `AudioInput.doa_angle` | required double | Direction-of-arrival angle |
| `AudioInput.channel_name` | optional string | Channel identifier |
| `AudioInput.vqe_type` | optional string | VQE type label |

The schema establishes the message shape, not whether the installed Plum firmware uses the same schema revision or whether the local logger emits this message in normal operation.

## Configuration behavior

The binary contains `BrokenMicConfigHandler::subscribeOnConfig(ConfigCapability*)`, indicating the detector configuration is subscribed to Quasar's runtime configuration capability. This is consistent with server-synchronized configuration being able to affect runtime settings.

Public configurations for other Yandex device models include:

```json
{
  "enabled": true,
  "rmsRatioThreshold": 0.8,
  "rmsRatioExceededCount": 25,
  "sendAudioData": false
}
```

Those values are not confirmed for Plum. They must not be copied into a Plum diagnosis as if they were device readings.

## Privacy and safety boundary

The protocol contains an `audio_data` field. Do not trigger forced detector runs, subscribe to the message, intercept it, or dump its payload as a shortcut to microphone health. A message intended for diagnostics may carry actual microphone audio.

The preferred path is a documented metadata-only status surface that returns detector verdict and RMS ratios without audio buffers. No such safe endpoint has been verified on this firmware.

## Evidence matrix

| Question | Current answer | Confidence |
| --- | --- | --- |
| Is the detector present in `maind`? | Yes, strings identify detector and logger components | High |
| Is the local detector enabled? | Yes, local `quasar.cfg` says `enabled: true` | High |
| Can runtime config update it? | Binary has a config subscription handler | High for subscription; exact source unknown |
| Does the schema support a verdict? | Yes, optional `detected` field | High for public schema |
| Does the schema support RMS ratios? | Yes | High for public schema |
| Is audio payload possible? | Yes, `AudioInput.audio_data` is required in the public schema | High for public schema |
| Is `sendAudioData=false` effective on this Plum? | Unknown | Not established |
| Does the installed logger send this message? | Unknown | Not established |

## References

- [Public Yandex source-tree index](https://github.com/ljvblfz/yandex_source_tree)
- [Plum documentation repository](https://github.com/Thedamem/plum-doc)
- [Quasar architecture notes](https://hackalice.me/internals/architecture/)
