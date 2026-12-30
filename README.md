<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" alt="highceiling" width="520">
  </picture>
</p>

<p align="center"><b>Sound from above, for any program on Linux.</b><br>
Sends games, films and music to your TV, soundbar or receiver as real Dolby Atmos over HDMI.</p>

---

Linux has no built-in way to send live sound as Dolby Atmos. highceiling adds an output with twelve places around the room, four of them overhead. Whatever plays there is encoded while it plays, and your soundbar or receiver lights up as Atmos.

```
$ highceiling on
On, at 80% volume. Restart programs that were already playing.

$ highceiling status
Atmos:   on
Output:  highceiling
Screen:  LG TV SSCR2 takes Dolby MAT
Encoder: files present
```

> **Early version.** It works on the machines [listed below](#where-it-has-run). It needs two files from your own copy of Dolby Access for Windows, which are not included here.

## Install

### 1. What you need

- A TV, soundbar or receiver on HDMI that takes **Dolby MAT**. `highceiling status` tells you if yours does.
- An **Arch-based system** (Arch, EndeavourOS, CachyOS). Ubuntu, Fedora and Debian don't work yet.
- **PipeWire** and systemd, and these packages:

  ```
  sudo pacman -S --needed git make python bubblewrap alsa-utils libpulse pipewire-pulse
  ```
- **Proton**, which runs the encoder. Installing Proton Experimental in Steam is enough. Without Steam, copy a Proton folder to `~/.local/share/highceiling/proton`.

### 2. Get highceiling

```
git clone https://github.com/lancekrogers/highceiling.git
cd highceiling
make install
```

This puts a link in `~/.local/bin`, so keep the folder.

### 3. Get the two encoder files

On a Windows PC, install [Dolby Access](https://apps.microsoft.com/detail/9n0866fs04w8) from the Microsoft Store. Then run this in PowerShell to copy the files to your desktop:

```powershell
$app = (Get-AppxPackage *DolbyAccess*).InstallLocation
Copy-Item "$app\DLLs\x64\DolbyMatEnc.dll", "$app\DLLs\x64\DolbyMatEngine.dll" ([Environment]::GetFolderPath('Desktop'))
```

Move both to a folder on your Linux machine, then:

```
highceiling setup ~/that-folder
```

Setup checks that they are versions it knows, and that the encoder really produces a stream.

## Use

| Command | What it does |
|---|---|
| `highceiling on` | Makes the Atmos output the default for every program |
| `highceiling off` | Goes back to the output you had |
| `highceiling status` | Shows what is on, and whether your screen can do it |
| `highceiling setup FOLDER` | Installs the encoder files, once |

The first time, it starts at 80% volume. After that it comes back as loud as you left it.

It doesn't come back by itself after a restart yet: run `highceiling on` again.

## Games and films

**Games:** turn it on, then start the game. A game has to make height sound itself, and some do when they see an output with twelve channels. The author of bc250-atmos got all four overhead channels from Cyberpunk 2077 through Proton. Games that place sounds as moving objects are not covered: Proton doesn't support those.

**Films that already have Atmos:** turn it **off**, and let the player pass the film's own Atmos through untouched. Kodi and mpv can do that. Played through highceiling, the player decodes the film first, and the overhead sound is usually lost.

## Good to know

- **A program has to send height sound for you to hear any.** It needs to play 7.1.4 sound. Stereo and 5.1 play too, but nothing is moved overhead.
- **Your soundbar says Atmos for everything** while it is on, even stereo, because it all goes out in one Atmos stream.
- **Sound arrives a little late.** The HDMI buffer alone adds a tenth of a second. Turn it off for rhythm games. `HIGHCEILING_BUFFER_MS` changes the buffer.
- **Kodi, Plex and others can't pass their own Dolby or DTS through** while it is on, because it keeps the HDMI output to itself.
- **Height is sent as fixed places, not moving objects.**

## How it works

```
your program  →  PipeWire output, 12 channels  →  Dolby's encoder, in Proton  →  HDMI  →  soundbar
```

- `spatial-sink` is the output your programs see. It passes the sound on in blocks of 10 ms.
- `matpipe` feeds each block to the encoder and returns a Dolby MAT stream.
- The encoder is a Windows file, so it runs in Proton. It is shut in with `bubblewrap`: no network, no access to your files, and only its own folder to write in.

## Where it has run

| Machine | Screen | Result |
|---|---|---|
| EndeavourOS, NVIDIA | LG TV with a Sonos Beam 2 | The Beam reports Dolby Atmos |
| EndeavourOS, AMD (GPD Pocket 4) | None yet | Encoder makes the same stream, byte for byte |

## Build it yourself

The built programs are in the repository. To build them again you need `gcc`, `pkg-config`, the PipeWire and ALSA headers, and `winegcc` from Wine:

```
make -B
```

## Remove

```
highceiling off
make uninstall
rm -r ~/.local/share/highceiling ~/.local/state/highceiling
```

## Credits and licence

highceiling is adapted from [bc250-atmos](https://github.com/MastaG/linux-cachyos-bc250/tree/HEAD/packages/bc250-atmos), which did the hard part first. The code is [MIT](LICENSE). The lettering in the logo is [Outfit](https://github.com/Outfitio/Outfit-Fonts).

Dolby's encoder files are not part of this project, are not covered by its licence, and must never be added to this repository.

This is an unofficial project. It is not made, approved or supported by Dolby. Dolby, Dolby Atmos and Dolby Access are trademarks of Dolby Laboratories. Other names belong to their owners.
