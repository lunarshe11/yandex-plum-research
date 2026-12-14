# audio routing

live inspection of the plum unit on 14 december 2026. the report records configuration and device labels. no audio routing was changed.

## quasar audio configuration

the active `audiod.audioDevice` section in `/system/vendor/quasar/quasar.cfg` reports:

| field | value |
| --- | --- |
| device | default |
| input rate | 48000 hz |
| output rate | 16000 hz |
| microphone channels | 2 |
| speaker reference channels | 1 |
| main channel | `vqe_0` |
| vqe preset | `plum` |
| vqe type | `yandex` |
| period size | 512 |
| sample size | 2 bytes |

audiosender lists `raw_mic_0`, `raw_mic_1`, `raw_spk_0`, `vqe_0`, and `vqe_bnr`. its configured player and spotter channel is `vqe_0`.

## alsa capture map

the live `/etc/alsa-audio-diagnostics/devices/plum.json` identifies the capture streams as:

| alsa index | channel | role |
| --- | --- | --- |
| 0 | `raw_mic_0` | microphone |
| 1 | `raw_mic_1` | microphone |
| 2 | `raw_spk_0` | feedback |

the matching `/etc/asound.conf` defines `multi_capture_raw` as an eight-channel capture stream from `hw:0,1`. it selects channels 0 and 2 for the two PDM microphones and channel 6 for hardware feedback labelled `TDMB_IN0`.

the capture path is wrapped by `capture_fault_inject` and `audio_metrics`. the default pcm uses an asymmetric configuration. playback goes to `speakers` and capture goes to `multi_capture`.

## playback map

`/tmp/asound-vol.conf` defines `speakers` as a soft-volume pcm with the `Master Playback Volume` control. it sends playback through `playback_metrics_tap`. `dmix_spk` mixes stereo output to `hw:0,0` at 48000 hz.

the detected sound card is `AMLAUGESOUND`. the playback device is `TDM-B-fs2105`. capture devices are `TDM-B-fs2105` and `PDM-dummy`.

## controls observed

at the time of inspection:

- `Loopback Enable` was enabled.
- `SPK mute` was off.
- both fs2105 amplifier channel switches were on.
- the PDM gain control reported zero.

the active hardware parameter files for playback and capture both reported `closed` during the snapshot. this is only an instantaneous observation.

## conclusion

`raw_spk_0` is explicitly labelled as a feedback channel in the device diagnostics configuration. it is part of the speaker reference path used by the audio system and is not a third microphone input.

the presence of `raw_spk_0` in audiosender's available channels does not establish that the speaker output is routed into the microphone uplink. changing a channel name would not change the underlying signal path. no such routing change was attempted.

the hackalice.me voice-path and processed-microphone pages describe the same broad design: raw microphone capture and a speaker reference for echo processing with a processed mono `vqe_0` output. those pages include observations from other firmware builds. the live files on this plum unit remain the primary evidence.

## references

- [voice path](https://hackalice.me/internals/voice/)
- [quasar architecture](https://hackalice.me/internals/architecture/)
- [processed microphone recipe](https://hackalice.me/recipes/microphone/)
