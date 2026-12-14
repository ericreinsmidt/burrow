#!/bin/sh
# Assemble out/sdcard.img from the kernel, device tree, boot script, root
# filesystem and the bootloader. The bootloader (make bootloader) must have run
# first; if it hasn't, say so rather than making an unbootable card.
set -eu
BOARD_DIR=$(dirname "$0")
BOOTLOADER="$BOARD_DIR/bootloader"

if [ ! -f "$BOOTLOADER/idbloader.img" ] || [ ! -f "$BOOTLOADER/u-boot.itb" ]; then
	echo "no bootloader in $BOOTLOADER: run 'make bootloader' first" >&2
	exit 1
fi
cp "$BOOTLOADER/idbloader.img" "$BOOTLOADER/u-boot.itb" "$BINARIES_DIR/"

# The kernel goes on the card LZ4-compressed, still named /Image: booti
# recognizes LZ4 by its first bytes and unpacks it itself. 7.1 MB read in about
# 104 ms and unpacked in about 60 ms (u-boot/0008), against about 204 ms to
# read the plain 14 MB. The frame format with independent blocks, which is what
# U-Boot's LZ4 takes (the kernel's own Image.lz4 is LZ4's legacy format).
"$HOST_DIR/bin/lz4" -9 -BI -f -q "$BINARIES_DIR/Image" "$BINARIES_DIR/Image.lz4"

# The farm partition, empty: ext4 with its journal, for what the farm keeps
# (its world, drawn ground and settings, Mesa's shader cache) and dropbear's
# host keys, so they last across boots on the read-only root. 4 KB blocks
# (mke2fs would pick 1 KB for a partition this small, and the drawn ground
# is 30 MB in one file); no blocks held back for root, who's the only one
# writing; its inode tables and journal written out here, so the device's
# first boot doesn't spend seconds zeroing them in the background. The same
# bytes every build: a fixed UUID, hash seed and time. 2 GiB (256 MiB until
# 2026-12-04, Eric: bigger for the beta; a few worlds' backups beside the
# world, each 30 to 37 MB with its ground, filled 256 once).
FARM_UUID=6c1f3a52-7d0e-4b8f-9a61-62757272770a
rm -f "$BINARIES_DIR/farm.ext4"
E2FSPROGS_FAKE_TIME=1795132800 "$HOST_DIR/sbin/mkfs.ext4" -q -F -L farm -b 4096 -m 0 \
	-U "$FARM_UUID" -E hash_seed="$FARM_UUID",lazy_itable_init=0,lazy_journal_init=0,root_owner=0:0 \
	"$BINARIES_DIR/farm.ext4" 2G

# The boot script, compiled from boot.cmd every build: Buildroot makes it
# only as it builds its U-Boot tools, so a boot.cmd changed after that never
# reached a card (every image of 2026-12-13 carried November 30's, which
# knows one system only, and a preview 7 card's update was never tried).
# Updates never change it, so a card goes out with the one it keeps: checked
# here to be the one with two systems.
"$HOST_DIR/bin/mkimage" -A arm64 -O linux -T script -C none -d "$BOARD_DIR/boot.cmd" "$BINARIES_DIR/boot.scr" > /dev/null
grep -q '/slot-b' "$BINARIES_DIR/boot.scr" || { echo "post-image: boot.scr isn't the two systems' boot script" >&2; exit 1; }

support/scripts/genimage.sh -c "$BOARD_DIR/genimage.cfg"

# The partition table's first usable LBA: 34, as stock cards have, not the
# 17652 genimage gives it (past U-Boot at 8 MiB). With 17652 a card written
# with Rufus on Windows doesn't boot: Rufus rewrites the primary header with
# the entries at first usable less 32, inside U-Boot, and Linux finds no
# partitions (gpt-first-usable.py). The container's own Python.
/usr/bin/python3 -I "$BOARD_DIR/gpt-first-usable.py" "$BINARIES_DIR/sdcard.img"
