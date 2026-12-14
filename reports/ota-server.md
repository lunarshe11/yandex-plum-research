# plum ota mirror

documentation for the user-provided OTA mirror and the Plum metadata format. no firmware was downloaded or installed during this research.

## endpoints

| purpose | url |
| --- | --- |
| server root | [http://144.76.194.29:62891/](http://144.76.194.29:62891/) |
| Plum directory | [http://144.76.194.29:62891/plum/](http://144.76.194.29:62891/plum/) |

the mirror address and the sample manifest below were supplied by the repository owner.

## metadata format

the Plum update manifest is a JSON object with these fields:

| field | type | purpose |
| --- | --- | --- |
| `hasUpdate` | boolean | whether an update is offered |
| `version` | string | target firmware version |
| `downloadUrl` | string | primary firmware archive URL |
| `crc32` | unsigned integer | archive CRC-32 value |
| `critical` | boolean | whether the update is marked critical |
| `updateId` | string | update identifier |
| `fallbackUrl` | string | alternate archive URL |
| `fallbackIp` | string | fallback download address |

## supplied metadata snapshot

the following example was provided for the Plum directory. URL values are written as ordinary JSON strings with `https://`; a backslash before the colon would not be valid JSON escaping.

```json
{
  "hasUpdate": true,
  "version": "0.379.1.10.4923759374.20261207.143",
  "downloadUrl": "https://quasar.s3.yandex.net/plum/ota/user/c81fb5de-dd11-4aed-97a7-bc9ca7f038a1/0.379.1.10.4923759374.20261207.143.zip",
  "crc32": 3786117365,
  "critical": true,
  "updateId": "171021",
  "fallbackUrl": "https://quasar.s3.yandex.net/plum/ota/user/c81fb5de-dd11-4aed-97a7-bc9ca7f038a1/0.379.1.10.4923759374.20261207.143.zip",
  "fallbackIp": "93.158.134.158"
}
```

this describes an update offer for firmware version `0.379.1.10.4923759374.20261207.143`, marked critical in the supplied metadata. the primary and fallback URLs point to the same HTTPS archive in this snapshot.

## availability check

on 14 december 2026, requests to both HTTP endpoints from the connected Gentoo workstation timed out without receiving an HTTP response. the endpoint addresses and manifest contents are therefore documented as user-supplied values, not independently verified live responses.

## update safety and verification

- `critical: true` is a manifest flag, not proof that the archive is compatible with every Plum board revision.
- CRC-32 is useful for detecting accidental archive corruption. it is not a cryptographic authenticity check.
- the mirror uses plain HTTP for the metadata endpoint. do not treat an unencrypted metadata response as authenticated.
- the device firmware tree includes an OTA public-key file at `/system/vendor/quasar/ota_script.pub`. its verification flow was not traced in this report.
- no update was downloaded, staged, triggered, or installed as part of this documentation task.
- preserve the current firmware and a recovery path before any future OTA experiment.

## related implementation notes

the hackalice.me architecture reference documents Quasar's `updatesd` role and the OTA script location. that explains where the update manager fits into the system, but it does not independently verify this mirror or the supplied manifest.

## references

- [server root](http://144.76.194.29:62891/)
- [Plum endpoint](http://144.76.194.29:62891/plum/)
- [Quasar architecture](https://hackalice.me/internals/architecture/)
- [OTA mirror reference in lite-kit](https://github.com/krevetkqqq/lite-kit)
