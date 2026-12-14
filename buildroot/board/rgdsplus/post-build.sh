#!/bin/sh
# Install the developer's SSH public key, if local/authorized_keys exists.
# local/ is gitignored, so the key never lands in the repository. Without a key
# nobody can log in over SSH (root has no password and dropbear turns down an
# empty one), which is what a release wants.
#
# A release (make release, BURROW_RELEASE=1) never has the key or the readout,
# whatever's in local/: the target folder is kept between builds, so both are
# taken out again if an earlier build put them in (Eric, 2026-12-03: the key
# would otherwise let its holder into every tester's unit over the cable).
set -eu
KEYS=$BR2_EXTERNAL_BURROW_PATH/../local/authorized_keys
RELEASE=${BURROW_RELEASE:-}

if [ -n "$RELEASE" ]; then
	rm -rf "$TARGET_DIR/root/.ssh"
elif [ -f "$KEYS" ]; then
	install -d -m 700 "$TARGET_DIR/root/.ssh"
	install -m 600 "$KEYS" "$TARGET_DIR/root/.ssh/authorized_keys"
fi

# Left by older builds in the target folder, which is kept between builds:
# the cable's USB drive, gone since 2026-12-05 (S10usbgadget)
rm -f "$TARGET_DIR/usr/share/burrow/cable/drive.img"

# The betas' marker, which gave their testers the time strip until the
# clock's tray took its place (Eric, 2026-12-13): the time strip is only
# for a card with /farm/dev now, and an older build's marker goes
rm -f "$TARGET_DIR/etc/burrow-beta"

# A release's own name for itself, if it's given one (make release VERSION=),
# shown on the cable page; otherwise the overlay's, put back as each build
# copies the overlay in
if [ -n "$RELEASE" ] && [ -n "${BURROW_VERSION:-}" ]; then
	printf '%s\n' "$BURROW_VERSION" > "$TARGET_DIR/etc/burrow-version"
fi

# Where your burrow's page looks for a newer burrow (the cable passes it on):
# a release's feed, make release FEED=URL (the latest.json make update
# writes, on GitHub Pages, one for betas and releases alike);
# otherwise the overlay's, empty: a development build looks nowhere
if [ -n "$RELEASE" ] && [ -n "${BURROW_FEED:-}" ]; then
	printf '%s\n' "$BURROW_FEED" > "$TARGET_DIR/etc/burrow-feed"
fi

# The build's number, for updates: when it was built (UTC, to the minute), so
# a later build always has a larger one. An update installs only over a
# smaller number (burrow-update): an older system might not load a newer
# farm's save. scripts/build.sh stamps it once for each build, beside the
# output (burrow-build), so the image made again after warming the shaders
# keeps it; a build without the stamp (Buildroot run by hand) gets the time.
if [ -s "$BASE_DIR/burrow-build" ]; then
	cp "$BASE_DIR/burrow-build" "$TARGET_DIR/etc/burrow-build"
else
	date -u +%Y%m%d%H%M > "$TARGET_DIR/etc/burrow-build"
fi

# The boot screen's readout (how long the boot took, in words and numbers)
# only on a card built for bring-up: with local/readout there. Otherwise the
# boot stays dark until the farm fades in.
if [ -z "$RELEASE" ] && [ -f "$BR2_EXTERNAL_BURROW_PATH/../local/readout" ]; then
	touch "$TARGET_DIR/etc/burrow-readout"
else
	rm -f "$TARGET_DIR/etc/burrow-readout"
fi

# rcS runs only what burrow needs: the USB gadget (S10usbgadget, which also
# brings up loopback) and dropbear. Packages install these others; each was
# measured at 10-30 ms of boot, and none earns it here:
#   S01seedrng   urandom-scripts: the kernel seeds its own RNG (5.18 and later)
#   S01syslogd   busybox: dmesg and pstore cover logging
#   S02klogd     busybox: likewise
#   S02sysctl    busybox: no sysctl.conf settings
#   S11modules   init scripts: Bluetooth's are the only modules, loaded by it
#   S40network   ifupdown-scripts: only loopback, now in S10usbgadget
#   S50crond     busybox: nothing to schedule
for script in S01seedrng S01syslogd S02klogd S02sysctl S11modules S40network S50crond; do
	rm -f "$TARGET_DIR/etc/init.d/$script"
done

# The root is read-only (etc/inittab): what changes lives on the card's farm
# and media partitions, mounted here by /etc/init.d/card. dropbear keeps its
# host keys on the farm partition, so they last from boot to boot: its
# package points /etc/dropbear at /var/run, where it would make new ones each
# boot, and every SSH login after a reboot would meet a changed host key.
install -d "$TARGET_DIR/farm" "$TARGET_DIR/media"
ln -sfn /farm/dropbear "$TARGET_DIR/etc/dropbear"

# Bluetooth starts well after the farm (src/bluetooth/bluetooth.c), not with
# the boot, and its pairings are kept on the farm partition. Of its
# packages, only what plays: bluetoothd, bluealsa and the bus, and the
# libraries they load; not their tools, nor ALSA's own configuration, which
# nothing here reads
rm -f "$TARGET_DIR/etc/init.d/S30dbus-daemon" "$TARGET_DIR/etc/init.d/S40bluetoothd"
rm -rf "$TARGET_DIR/var/lib/bluetooth"
ln -sfn /farm/bluetooth "$TARGET_DIR/var/lib/bluetooth"
rm -rf "$TARGET_DIR/var/lib/bluealsa"
ln -sfn /tmp/bluealsa "$TARGET_DIR/var/lib/bluealsa"
for tool in aserver bluealsa-cli bluealsa-aplay a2dpconf \
	dbus-send dbus-test-tool dbus-monitor dbus-launch dbus-update-activation-environment dbus-run-session dbus-cleanup-sockets dbus-uuidgen \
	gi-compile-repository gi-decompile-typelib gi-inspect-typelib gio gio-querymodules gdbus gsettings gresource gapplication gobject-query \
	glib-compile-schemas pcre2test pcre2grep; do
	rm -f "$TARGET_DIR/usr/bin/$tool"
done
rm -f "$TARGET_DIR/etc/bluetooth/input.conf" "$TARGET_DIR/etc/bluetooth/network.conf" \
	"$TARGET_DIR"/usr/lib/libatopology.so* "$TARGET_DIR"/usr/lib/libgirepository-2.0.so* "$TARGET_DIR"/usr/lib/libpcre2-posix.so*
rm -rf "$TARGET_DIR/usr/share/alsa" "$TARGET_DIR/etc/alsa" "$TARGET_DIR/usr/lib/alsa-lib" "$TARGET_DIR/usr/share/glib-2.0"

# Of exfatprogs, only what the first boot formats the media partition with
# and the check of one not unmounted cleanly; of util-linux's partition
# tools, only partx, which tells the kernel of the partitions the first boot
# adds
for tool in tune.exfat exfatlabel dump.exfat exfat2img defrag.exfat addpart delpart resizepart; do
	rm -f "$TARGET_DIR/usr/sbin/$tool" "$TARGET_DIR/sbin/$tool" "$TARGET_DIR/usr/bin/$tool"
done

# Finder leaves .DS_Store files in the overlay folders on a Mac
find "$TARGET_DIR" -name .DS_Store -delete
