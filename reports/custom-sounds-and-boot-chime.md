# custom sounds and startup chime

tested documentation and local configuration notes for the Amlogic Plum platform. the commands below are examples only. no sound file was copied and no startup hook was installed.

## what is already on this device

the device contains these sound directories:

- `/system/vendor/quasar/sounds/common`
- `/system/vendor/quasar/sounds/ru-RU`
- `/data/quasar/data/sounds/common`
- `/data/quasar/data/sounds/ru-RU`

the system image includes `common/boot.wav`, notification, timer, bluetooth, call, and spotter sounds. the writable data directory contains localized and downloaded sound assets. Quasar's `file_player_capability.sound_storage` uses `${DATA}/data/sounds` as its sound storage path and `${QUASAR}/sounds` as its default sound path.

the empty marker `/data/quasar/data/no_boot_sound` was present during inspection. its meaning was not established from the init scripts or readable configuration. do not delete or rename it as part of this recipe.

## play a local file once

create a separate custom sound directory and put an audio file there. do not overwrite Quasar's stock sound files.

```sh
mkdir -p /data/sounds
```

copy a file to `/data/sounds/chime.mp3` using ADB push, SCP, or another trusted file transfer method.

the documented Amlogic playback command is:

```sh
cd /system/vendor/quasar
LD_LIBRARY_PATH=/system/vendor/quasar:libs ./maind --gst-launch \
  "filesrc location=/data/sounds/chime.mp3 ! decodebin ! audioconvert ! audioresample ! alsasink"
```

this uses the built-in GStreamer support in `maind`. `alsasink` writes to the default ALSA playback path, which uses the software Master volume and the TDM-B / FS2105 speaker route on this unit.

## play a network stream

the hackalice.me recipe describes replacing `filesrc` with `souphttpsrc` for an internet stream. use a direct media URL that the device can access:

```sh
cd /system/vendor/quasar
LD_LIBRARY_PATH=/system/vendor/quasar:libs ./maind --gst-launch \
  "souphttpsrc location=https://example.invalid/audio.mp3 ! decodebin ! audioconvert ! audioresample ! alsasink"
```

the example URL is a placeholder, not a working stream.

## make a startup sound

the documented approach is a small init script under `/etc/init.d`. the script starts the GStreamer pipeline in the background so the boot sequence can continue.

an example is included in [`examples/S98chime.example`](../examples/S98chime.example). to install it manually after choosing your own file:

```sh
mkdir -p /data/sounds
# copy your own sound to /data/sounds/chime.mp3

mount -o remount,rw /
cp /data/opt/S98chime.example /etc/init.d/S98chime
chmod 755 /etc/init.d/S98chime
sync
mount -o remount,ro /
```

the sample assumes the file exists at `/data/sounds/chime.mp3`. it does not play until the file is installed and the script is enabled.

### startup order on this firmware

the init system executes `/etc/init.d/S??*` in lexical order. the observed sequence includes:

1. `S91alsa` starts the ALSA playback device.
2. `S92hw_audio_loopback` enables hardware audio loopback.
3. `S98chime` would start the optional chime if installed.
4. `S98cpu-clock` starts the custom clock display and RGB ring.
5. `S99quasar` starts Quasar.

the sample uses the same `S98` slot as the existing custom clock service. the filename `S98chime` sorts before `S98cpu-clock`, so the chime is launched first. confirm the speaker's audio readiness after a full reboot before relying on it.

## remove the startup sound

```sh
mount -o remount,rw /
rm -f /etc/init.d/S98chime
sync
mount -o remount,ro /
```

this only removes the custom init hook. it does not remove the file under `/data/sounds`.

## format conversion

the recipe documents conversion to mono Opus at 48 kHz:

```sh
ffmpeg -i input.mp3 -c:a libopus -ar 48000 -ac 1 -b:a 64k output.opus
```

the local device does not currently have `ffmpeg` or `ffprobe` installed. convert the audio on a separate computer if Opus is needed. GStreamer decode support depends on the installed plugins.

## important distinctions

- `/data/sounds` is a custom directory for files played by the standalone GStreamer command.
- `/data/quasar/data/sounds` is Quasar's writable sound storage.
- `/system/vendor/quasar/sounds` contains firmware-provided defaults and is read-only after boot.
- replacing an existing system sound is different from playing a separate custom file. preserve the original before editing stock content.
- the observed `no_boot_sound` marker was left untouched. its exact behavior on this firmware is unresolved.

## references

- [hackalice.me: custom sounds](https://hackalice.me/recipes/sounds/)
- [hackalice.me: quasar architecture](https://hackalice.me/internals/architecture/)
- [hackalice.me: Fastfetch](https://hackalice.me/recipes/fastfetch/)
