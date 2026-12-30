#!/bin/bash
# encoder.sh [setup] : runs the encoder (sound on stdin, stream on stdout) in Proton.
# WINEARCH=wow64: works without the system's 32-bit libraries, which only Steam users tend to have.
# No network, no sound server, no access to the user's files; writes only to its own folder.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); D=${XDG_DATA_HOME:-$HOME/.local/share}/highceiling
S=${XDG_DATA_HOME:-$HOME/.local/share}/Steam
[ -n "$HIGHCEILING_TEST" ] || for n in DolbyMatEnc.dll DolbyMatEngine.dll; do [ -s "$D/$n" ] || { echo "$n is missing: run: highceiling setup FOLDER" >&2; exit 1; }; done
for p in "$D/proton" "$S/steamapps/common/Proton - Experimental" "$S"/steamapps/common/Proton\ [0-9]* "$S"/compatibilitytools.d/* /usr/share/steam/compatibilitytools.d/*; do
	[ -x "$p/files/bin/wine" ] && [ -d "$p/files/share/default_pfx" ] && { P=$p/files; break; }
done
[ -n "$P" ] || { echo "no Proton found: install Proton Experimental in Steam" >&2; exit 1; }
mkdir -p "$D"
STAMP="$P $(stat -c %Y "$P/share/default_pfx/system.reg")"
if [ "$(cat "$D/wine/.for" 2>/dev/null)" != "$STAMP" ]; then # new, or Proton was updated
	[ ! -e "$D/wine" ] || rm -r "${D:?}/wine"
	bash "$HERE/make-prefix.sh" "$P" "$D/wine"; NEW=1
fi
A=$D/wine/drive_c/highceiling; mkdir -p "$A"
cp -u "$HERE/matpipe.exe" "$HERE/helper/windows.devices.display.core.dll" "$A/"
for n in DolbyMatEnc.dll DolbyMatEngine.dll; do [ ! -s "$D/$n" ] || cp -u "$D/$n" "$A/"; done
run() { bwrap --ro-bind /usr /usr --symlink usr/lib /lib --symlink usr/lib /lib64 --symlink usr/bin /bin --symlink usr/bin /sbin --ro-bind /etc /etc --proc /proc --dev /dev \
 --tmpfs /tmp --tmpfs "/run/user/$(id -u)" --ro-bind "$P" "$P" --bind "$D/wine" /wine --setenv HOME /tmp --setenv WINEPREFIX /wine --setenv WINEDEBUG -all --setenv WINEARCH wow64 --setenv XDG_RUNTIME_DIR "/run/user/$(id -u)" \
 --unsetenv DISPLAY --unsetenv WAYLAND_DISPLAY --unshare-net --unshare-pid --unshare-ipc --die-with-parent --new-session --chdir /wine/drive_c/highceiling "$P/bin/wine" matpipe.exe 0x1FFE 12; }
# The first start sets the Wine folder up and must not be cut short: done here once, with nothing to encode.
if [ -n "$NEW" ]; then run </dev/null >/dev/null 2>&1 || true; echo "$STAMP" > "$D/wine/.for"; fi
[ "$1" = setup ] || run
