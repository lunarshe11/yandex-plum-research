# live system survey

observations collected from the running yandex plum evt2 on 14 december 2026. this is a read-only snapshot. values such as temperature, free memory, process ids, and open listeners can change between boots.

## firmware and hardware

| item | live observation |
| --- | --- |
| device-tree model | Yandex Plum EVT2 |
| firmware | 0.376.1.33.4897198758.20261127.140.EXP |
| kernel | Linux 4.9.113, aarch64, PREEMPT |
| cpu architecture | armv8-a, four processors |
| memory | 243488 kB total |
| available memory at capture | 144128 kB |
| thermal zone | soc_thermal |
| temperature at capture | 43000 millidegrees celsius |

the device page on hackalice.me describes the plum platform as amlogic axg / a113x with four cortex-a53 cores. its published kernel baseline is 4.9.68, while this unit currently reports 4.9.113. use the live firmware output when documenting this specific unit.

## flash and mounts

the mtd table contains bootloader, tpl, boot, system, nv, bkupgrade, recovery, and recovery_fs partitions.

- / is ubi0:rootfs and currently mounts read-only.
- /bkupgrade is a separate ubifs mount and currently mounts read-write.
- /data is a symlink to /bkupgrade/data.

custom scripts and packages are kept under /data/opt. system edits under /etc require the root filesystem to be remounted read-write and should be treated as firmware-sensitive.

## boot and quasar

the system uses busybox init and /etc/init.d/rcS. startup scripts are run in lexical order.

- S00hostname reads /etc/hostname.conf and applies the locale-specific hostname.
- S98cpu-clock starts the custom cpu temperature display script.
- S99quasar invokes /system/vendor/quasar/onboot.sh.
- quasar_launcher2 starts several roles of /system/vendor/quasar/maind.

the running roles observed in the process list were platformd, mediad, telemetry, updatesd, and fluent-bitd. they are roles of the same maind binary, not five separate applications.

## audio path

the active quasar configuration contains these values:

| setting | value |
| --- | --- |
| input rate | 48000 hz |
| output rate | 16000 hz |
| microphone channels | 2 |
| speaker reference channels | 1 |
| main channel | vqe_0 |
| vqe preset | plum |
| vqe type | yandex |
| period size | 512 |
| sample size | 2 bytes |

audiosender lists raw_mic_0, raw_mic_1, raw_spk_0, vqe_0, and vqe_bnr. vqe_0 is configured as both the player channel and the spotter channel. raw_spk_0 is also listed for audio analysis and dumping.

alsa reports one sound card named AML-AUGESOUND. its capture devices are TDM-B-fs2105 and PDM-dummy; TDM-B-fs2105 is also the playback device. mixer controls include Loopback Enable, PDM Gain, SPK mute, and the fs2105 amplifier controls.

the presence of raw_spk_0 in quasar configuration does not prove that the speaker signal is currently routed into the microphone uplink or exposed as an alsa capture device. that would need a separate, controlled audio-path test. the hackalice.me voice-path notes describe vqe_0 as the processed microphone output and document a plum configuration with two microphones, one speaker reference channel, and mono 16 khz output.

## bluetooth

the running stack contains bluetoothd, bluealsa, bluealsa-aplay, and the default bluez agent. the startup scripts are S50hci0 through S54default-bluez-agent.

the helper yandex-wifichipmodel currently reports Amlogic. S50hci0 therefore selects the Amlogic attach branch, which uses hciattach on ttyS1. this describes the firmware's runtime selection; it does not identify the radio silicon by itself.

## packages and plugin managers

the installed package client is /data/opt/bin/yse. its help output identifies two package sources: Entware/opkg and GitHub .yap registries. the installed list includes Entware base utilities and fastfetch 2.70.0 from the yapkg registry.

the fastfetch package metadata is stored under /data/opt/yap/fastfetch and points to its bundled binary.

no yamd process, YAM startup script, YAM data directory, or listener on port 8099 was found in this snapshot. yse and YAM are different tools: yse installs command-line packages, while YAM provides a plugin daemon and web interface. do not treat an installed yse package as evidence that YAM is installed.

## network listeners

the current listener snapshot included:

| port | documented role | live binding observed |
| --- | --- | --- |
| 1961/tcp | glagol local control api | ipv6 wildcard |
| 2222/tcp | dropbear ssh | all interfaces |
| 5555/tcp | android debug bridge | all interfaces |
| 7447/tcp | zenoh | all interfaces |
| 5081/tcp | sip telephony | all interfaces |
| 53/tcp | unbound dns | loopback only |
| 11124/tcp | multiroomd | loopback only |

multiple additional quasar listeners were bound to loopback in the 98xx and 99xx ranges. no listener on 8099 or 8088 was present in the captured list.

ssh and adb being bound to all interfaces means they are reachable from devices that can access the speaker over the local network. keep router port forwarding disabled and limit access to a trusted lan. this report intentionally omits the device's local ip, bluetooth address, ssh key paths, and authentication fields.

## led and display

the sysfs led class exposes nine rgb ring channels, arranged as three red, three green, and three blue entries. the clock display exposes white segment entries A through H, plus degree and additional display segments.

the existing S98cpu-clock startup hook and /data/opt/bin/cpu-clock.sh were present. the temperature source /sys/class/thermal/thermal_zone0/temp returned 43000 at the time of inspection.

## documentation checked

- [plum device profile](https://hackalice.me/devices/station-lite2/)
- [quasar architecture](https://hackalice.me/internals/architecture/)
- [network and ports](https://hackalice.me/platform/quasar-api/)
- [alice voice path](https://hackalice.me/internals/voice/)
- [processed microphone recipe](https://hackalice.me/recipes/microphone/)
- [yse package manager](https://hackalice.me/packages/)
- [yam and betteryam](https://hackalice.me/recipes/packagemanagers/)
- [led patterns](https://hackalice.me/recipes/led/)

## open items

- confirm the physical audio routing for raw_spk_0 before describing it as a microphone source.
- decide whether ssh and adb should remain reachable from every interface on the trusted lan.
- verify the bluetooth pairing database with commands supported by the installed bluez version.
- verify custom startup behavior after a cold boot and after any firmware update.
