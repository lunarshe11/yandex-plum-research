# text input and voice output

research note for sending text to the plum station and checking whether alice can answer through the speaker. this report distinguishes the interactive `q` workflow, direct text vocalization, and the underlying dialogue path.

## interactive q workflow

the user clarified the actual interaction:

1. start the quasar CLI with `q cli`.
2. at the CLI prompt, enter `q`.
3. enter a text request.
4. the CLI returns an answer.

this is the observed user workflow. the exact internal mapping of the interactive `q` command to quasar capabilities has not yet been traced on the live firmware. in particular, this report does not claim that the command is a direct wrapper for `Vins.TextInput` until that mapping is verified.

the important distinction is that `q` is entered inside the running `q cli` session. it is not a shell command named `q cli` with the request appended as an argument.

## dialogue text input and spoken response

the plum voice-path research documents `Vins.TextInput` as a text-input route in the alice application flow. it bypasses speech recognition and allows text to enter the dialogue pipeline. a generated response can travel through the normal `AliceResponse` pipeline, including `TtsSpeak` for spoken output.

this provides a plausible architecture for text-in / spoken-answer behavior. however, the precise relationship between the interactive `q` command and `Vins.TextInput` has not been confirmed on this device. whether the answer returned by the interactive CLI is also played through the speaker remains to be tested.

## speak supplied text

the separate plum-specific `START_VOCALIZE` path asks the station's alice capability to vocalize supplied text. the documented implementation uses the existing station session and local quasar IPC:

- the host-side client connects over SSH.
- on the station, `socat` forwards the request to the local IPC endpoint at `127.0.0.1:9875`.
- the request is a length-prefixed protobuf remoting frame.
- `AliceCapability` receives method `START_VOCALIZE` (18).
- the directive carries the text and append mode.
- the station uses its normal cloud-backed alice voice output.

this speaks the supplied phrase. it does not ask alice to understand the phrase or generate a conversational answer.

an external reference implementation, `contrib/alice-say.py`, documents this path for Lite 2 / Plum. its author notes that the request frame was checked on Plum firmware `0.369.1.50.4794654278.20261021.133`; event subscription and completion-event handling are less firmly verified. the script runs on the host and does not install files or change startup configuration on the station.

## operation comparison

| operation | purpose | verification status |
| --- | --- | --- |
| `q cli`, then interactive `q`, then text | user-reported interactive text request that returns an answer | workflow reported by user; spoken playback and internal mapping pending |
| `Vins.TextInput` | submits text into the alice dialogue pipeline | documented route; mapping to interactive `q` not confirmed |
| `START_VOCALIZE` | speaks the exact supplied text | documented by an external Plum reference implementation |

## current status

- [x] record the user's interactive `q cli` → `q` → text workflow.
- [x] distinguish dialogue requests from direct text vocalization.
- [x] document the Plum-specific `START_VOCALIZE` reference implementation.
- [ ] trace the interactive `q` command to its actual Quasar capability on this firmware.
- [ ] test whether a response from interactive `q` is spoken through the station speaker.
- [ ] confirm whether the dialogue route can be invoked non-interactively or exposed through a local wrapper.

no live device configuration was changed as part of this documentation.

## references

- [voice path and alice response routing](https://hackalice.me/internals/voice/)
- [custom sounds and plum text vocalization](https://hackalice.me/recipes/sounds/)
- [reference client: alice-say.py](https://github.com/Marker284/yandex-station-extended/blob/main/contrib/alice-say.py)
