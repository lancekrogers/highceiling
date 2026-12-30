# linux-atmos

Send sound from any program on Linux to a TV, soundbar or receiver as real Dolby Atmos over HDMI. The name is a placeholder.

It adds an output with twelve places (7.1.4, four of them overhead). Whatever plays there is encoded as it plays, by Dolby's own encoder from your copy of Dolby Access for Windows, and sent to the screen as Dolby MAT.

```
./atmos setup FOLDER   # once: the folder with DolbyMatEnc.dll and DolbyMatEngine.dll
./atmos on             # the new output becomes the default
./atmos status
./atmos off            # back to the output you had
```

**This repository does not contain Dolby's files, and must never.** You take them from your own Dolby Access.

## What it needs

- A TV, soundbar or receiver on HDMI that takes Dolby MAT. `atmos status` says if yours does.
- PipeWire, systemd, `bubblewrap`, `pactl`, `aplay` and `python3`.
- Proton: from Steam, or its folder copied to `~/.local/share/linux-atmos/proton`. Steam itself and 32-bit libraries are not needed.
- For now, an Arch-based system. Others keep their libraries in other places, which `encoder.sh` does not handle yet.

## Where it has run

| Machine | Result |
|---|---|
| EndeavourOS, NVIDIA, LG B5 and Sonos Beam 2 | The Beam reports Dolby Atmos. |
| EndeavourOS, AMD (GPD Pocket 4) | Makes the same stream, byte for byte. Not yet tried on a screen. |

## Before it is made public

- Read Dolby Access's own licence, and decide on a name that does not use Dolby's trademarks.
- `extract-dolby-dlls.sh` points to a third-party download site. Replace that with taking the files from an installed Dolby Access.
- Ubuntu, Fedora and Steam Deck; an installer that says what is missing; starting by itself after a restart.

Adapted from bc250-atmos (MIT) in [linux-cachyos-bc250](https://github.com/MastaG/linux-cachyos-bc250/pull/53).
