# yandex plum research

notes and experiment reports for a rooted yandex station lite 2 based on the plum platform.

the repository records observed system details, configuration changes, tests, and unresolved issues. entries distinguish confirmed results from assumptions and pending checks.

## device

- platform: plum
- model family: yandex station lite 2
- architecture: aarch64
- operating system: buildroot 2020.02.1
- kernel: linux 4.9.113
- soc: amlogic axg
- cpu: 4 cores, up to 1.20 ghz
- reported memory: about 237.78 mib

## reports

- [device baseline](reports/device-baseline.md)
- [system changes](reports/system-changes.md)
- [display and leds](reports/display-and-leds.md)
- [shell and fastfetch](reports/shell-and-fastfetch.md)
- [bluetooth](reports/bluetooth.md)
- [experiments and open items](experiments/README.md)
- [live system survey](reports/live-system-survey.md)

## reporting rules

- record commands and paths only when they were observed during the session.
- label unverified behavior as pending.
- do not publish passwords, private keys, pairing secrets, local network details, or device-specific identifiers.
- keep the reports in lowercase prose where possible. preserve case in paths, commands, and upstream identifiers.
