![burrow: an ant farm you can hold](social.jpg)

burrow is a full operating system for the Anbernic RG DS Plus that keeps a
colony of ants alive, with music and read-along audiobooks to listen to while
you watch. It isn't a game.

This repository holds the source for burrow's third-party parts. Everything else of burrow's is all rights reserved.

## Getting burrow

Follow the steps at https://burrow.town/beta to put burrow on a card. Each
[release](../../releases) here holds that version's image and update, and the
source archives for the third-party parts in it, listed with their checksums
in `sources.sha256`.

- Website: https://burrow.town
- Discord, for the beta: https://discord.gg/r9CaXp3wxS

## Building

The configs, patches and scripts the third-party parts were built with are
here, as their licenses require. burrow's own programs aren't, so they don't
build a card.

## Third-party parts and their licenses

Everyone burrow owes, in full (the scientists, the photographers and recordists, the readers, and every piece of software), is in [CREDITS.md](CREDITS.md), the same as [burrow.town/credits](https://burrow.town/credits). The parts below are the ones in the card's image.

| Part | Version | License | License text |
|---|---|---|---|
| Linux, with ROCKNIX's panel driver and the board's patches | 7.1.2 | GPL-2.0 (with the Linux syscall note) | `legal-info/licenses/linux-7.1.2/` |
| The RG DS Plus device tree, from ROCKNIX | | GPL-2.0+ or MIT | `legal-info/licenses/linux-7.1.2/` |
| Linux kernel headers | 6.19.14 | GPL-2.0 (with the Linux syscall note) | `legal-info/licenses/linux-headers-6.19.14/` |
| U-Boot, with the board's patches | v2025.10 | GPL-2.0+ | `third-party/u-boot/` |
| Rockchip's DDR init and BL31 (rkbin), in the boot loader | rkbin 3e288fe | Rockchip's binary license | `third-party/rkbin/LICENSE` |
| The speaker amps' settings file (aw88166_acf.bin), by Awinic, from ROCKNIX's extra-firmware | efd83c6 | none stated; credited to Awinic and ROCKNIX | |
| Buildroot | 2026.02.3 | GPL-2.0+ | `third-party/buildroot/` |
| BusyBox | 1.37.0 | GPL-2.0 | `legal-info/licenses/busybox-1.37.0/` |
| glibc | 2.42 | LGPL-2.1+ (library), GPL-2.0+ (programs) | `legal-info/licenses/glibc-*/` |
| GCC's runtime libraries | 15.2.0 | GPL-3.0 with the GCC Runtime Library Exception | `legal-info/licenses/gcc-final-15.2.0/` |
| libxcrypt | 4.5.2 | LGPL-2.1+ | `legal-info/licenses/libxcrypt-4.5.2/` |
| util-linux (its libraries and partition tools) | 2.41.4 | GPL-2.0+, LGPL-2.1+ and others | `legal-info/licenses/util-linux-2.41.4/` |
| exfatprogs | 1.2.9 | GPL-2.0+ | `legal-info/licenses/exfatprogs-1.2.9/` |
| FFmpeg (libavcodec and libavutil, the AAC and ALAC decoders only) | 6.1.5 | LGPL-2.1+ | `legal-info/licenses/ffmpeg-6.1.5/` |
| Mesa (Panfrost, EGL, GBM, OpenGL ES) | 25.0.7 | MIT | `legal-info/licenses/mesa3d-burrow-25.0.7/` |
| libdrm | 2.4.131 | MIT | `legal-info/licenses/libdrm-2.4.131/` |
| Dropbear | 2026.91 | MIT and others | `legal-info/licenses/dropbear-2026.91/` |
| Expat | 2.8.1 | MIT | `legal-info/licenses/expat-2.8.1/` |
| libpthread-stubs | 0.5 | MIT | `legal-info/licenses/libpthread-stubs-0.5/` |
| zlib | 1.3.2 | Zlib | `legal-info/licenses/libzlib-1.3.2/` |
| Opus | 1.6.1 | BSD-3-Clause | `legal-info/licenses/opus-1.6.1/` |
| Josefin Sans (Santiago Orozco, The Josefin Sans Project Authors) | 2.001 | SIL Open Font License 1.1 | `third-party/fonts/OFL.txt` |
| Literata (TypeTogether, The Literata Project Authors) | 3.103 | SIL Open Font License 1.1 | `third-party/fonts/OFL-literata.txt` |
| stb_truetype, stb_vorbis, stb_image (Sean Barrett) | | public domain or MIT | |
| dr_mp3, dr_flac, dr_wav (David Reid) | | public domain or MIT-0 | |
| The tz database's zone.tab | 2026f | public domain | |
| The Milky Way photograph (ESO/S. Brunier), changed | | CC BY 4.0, https://creativecommons.org/licenses/by/4.0/ | |
| Photographs, textures and recordings (NASA, Poly Haven, Freesound and others) | | public domain or CC0 | `CREDITS.md` |

## Pull requests

Pull requests aren't accepted. To report a bug or share an idea, come to the
Discord.
