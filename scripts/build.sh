#!/bin/sh
# Runs inside the build container. /src is this repository (read-only); /work is
# a Docker volume, because Buildroot needs a case-sensitive filesystem and the
# Mac's isn't.
set -eu

BUILDROOT_VERSION=2026.02.3
BUILDROOT=/work/buildroot-$BUILDROOT_VERSION
OUTPUT=${BURROW_OUTPUT:-/work/output}

mkdir -p /work/dl
if [ ! -d "$BUILDROOT" ]; then
	tarball=/work/dl/buildroot-$BUILDROOT_VERSION.tar.xz
	[ -f "$tarball" ] || wget -q -O "$tarball" "https://buildroot.org/downloads/buildroot-$BUILDROOT_VERSION.tar.xz"
	tar -C /work -xf "$tarball"
fi

# The speaker amps' settings file (aw88166_acf.bin), built into the kernel.
# From ROCKNIX's extra-firmware repository, pinned to the commit that added
# it and checked. No license is stated for it.
AMP_COMMIT=efd83c69dfb475b6d8a8a3a9609419f5e18be202
AMP_SHA256=3f8a6a7fdd2dd550de620caf51828b8d62385542d4aec47450b7e68ce9c23794
mkdir -p /work/firmware
amp=/work/firmware/aw88166_acf.bin
if [ ! -f "$amp" ] || [ "$(sha256sum "$amp" | cut -d' ' -f1)" != "$AMP_SHA256" ]; then
	wget -q -O "$amp.part" "https://raw.githubusercontent.com/ROCKNIX/extra-firmware/$AMP_COMMIT/RK3566/aw88166_acf.bin"
	[ "$(sha256sum "$amp.part" | cut -d' ' -f1)" = "$AMP_SHA256" ] || { echo "aw88166_acf.bin: wrong checksum" >&2; exit 1; }
	mv "$amp.part" "$amp"
fi

# The Bluetooth chip's firmware, from linux-firmware's own repository at a
# release, each file checked (package/burrow-bluetooth says what they are)
FIRMWARE_RELEASE=20251011
while read -r sha256 file; do
	firmware=/work/firmware/${file##*/}
	if [ ! -f "$firmware" ] || [ "$(sha256sum "$firmware" | cut -d' ' -f1)" != "$sha256" ]; then
		wget -q -O "$firmware.part" "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/$file?h=$FIRMWARE_RELEASE"
		[ "$(sha256sum "$firmware.part" | cut -d' ' -f1)" = "$sha256" ] || { echo "$file: wrong checksum" >&2; exit 1; }
		mv "$firmware.part" "$firmware"
	fi
done <<'FILES'
3baa2eeaa43c959054687a67771e7435e73b2ff3e79dfb765121d8b7dc719391 rtl_bt/rtl8821cs_fw.bin
6ddeb15f23588053e00cb08d25588bd7cf98d60fa93d9478efcef4ae8064a7ac rtl_bt/rtl8761b_config.bin
a61351665b4f264f6c631364f85b907d8f8f41f8b369533ef4021765f9f3b62e LICENCE.rtlwifi_firmware.txt
FILES

make -C "$BUILDROOT" O="$OUTPUT" BR2_EXTERNAL=/src/buildroot BR2_DL_DIR=/work/dl rgdsplus_defconfig
# As fast as the machine goes: independent packages build side by side
# (BR2_PER_PACKAGE_DIRECTORIES), each with all the cores. Goals run one after
# another, so "linux-dirclean all" never cleans while it builds.
jobs=$(nproc)
# This build's number, for updates (post-build.sh puts it in /etc/burrow-build)
date -u +%Y%m%d%H%M > "$OUTPUT/burrow-build"
if [ $# -eq 0 ]; then
	make -C "$OUTPUT" -j"$jobs"
else
	for goal in "$@"; do
		make -C "$OUTPUT" -j"$jobs" "$goal"
	done
fi
