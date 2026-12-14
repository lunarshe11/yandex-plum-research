# text input and voice output

research note for sending text to the plum station and hearing speech from its speaker. this report separates direct text-to-speech from a full alice dialogue request.

## two different operations

### speak supplied text

the plum-specific `START_VOCALIZE` path asks the station's alice capability to vocalize text. the documented implementation uses the existing station session and local quasar IPC:

- the host-side client connects over SSH.
- on the station, `socat` forwards the request to the local IPC endpoint at `127.0.0.1:9875`.
- the request is a length-prefixed protobuf remoting frame.
- `AliceCapability` receives method `START_VOCALIZE` (18).
- the directive carries the text and append mode.
- the station uses its normal cloud-backed alice voice output.

this speaks the supplied phrase. it does not ask alice to understand the phrase or generate a conversational answer.

an external reference implementation, `contrib/alice-say.py`, documents this path for Lite 2 / Plum. its author notes that the request frame was checked on Plum firmware `0.369.1.50.4794654278.20261021.133`; event subscription and completion-event handling are less firmly verified. the script runs on the host and does not install files or change startup configuration on the station.

## send text as a dialogue input

the separate dialogue path is `Vins.TextInput`. this is the text-input route used by the alice application flow and bypasses speech recognition. a response can then arrive through the normal `AliceResponse` pipeline, including `TtsSpeak` for spoken output.

the existence of this route is documented in the plum voice-path research. however, this repository does not yet contain a verified, working direct `q` CLI invocation for submitting arbitrary text through `Vins.TextInput` on this device.

## what q cli does and does not establish

the presence of the `q` command or its `cli` subcommand does not by itself mean that it exposes a text-input interface. no exact `q` command for `Vins.TextInput` has been verified in this research.

therefore, do not treat these operations as interchangeable:

| operation | result |
| --- | --- |
| `START_VOCALIZE` | speaks the exact supplied text |
| `Vins.TextInput` | submits text as a dialogue input; alice may generate a reply |
| `q cli` | no verified arbitrary-text command recorded here |

## current status

- [x] plum-specific `START_VOCALIZE` mechanism documented by an external reference implementation.
- [x] distinction between vocalization and dialogue text input recorded.
- [ ] test a host-side command that speaks a short phrase through the station.
- [ ] identify and verify the actual `Vins.TextInput` transport for this firmware.
- [ ] verify whether the dialogue route can be safely exposed through a local wrapper command.
- [ ] confirm that a generated dialogue reply is played through the station speaker.

no live device configuration was changed as part of this documentation.

## references

- [voice path and alice response routing](https://hackalice.me/internals/voice/)
- [custom sounds and plum text vocalization](https://hackalice.me/recipes/sounds/)
- [reference client: alice-say.py](https://github.com/Marker284/yandex-station-extended/blob/main/contrib/alice-say.py)
