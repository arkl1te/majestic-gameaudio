Game Audio for Majestic Media Player: licenses
===============================================

Game Audio itself is under the ISC license (Game-Audio.txt).

vgmstream (release r2168) is built into Game Audio's library, with the two CELT
versions (0.6.1 and 0.11.0) it decodes some FSB files with: ISC-style license
(vgmstream.txt; it also covers the decoders vgmstream carries in its source) and
BSD-3-Clause (CELT.txt).
Sources: https://github.com/vgmstream/vgmstream/tree/r2168
         https://downloads.xiph.org/releases/celt/celt-0.6.1.tar.gz
         https://downloads.xiph.org/releases/celt/celt-0.11.0.tar.gz

On Linux its other codecs are the system's own libraries (mpg123, libvorbis,
FFmpeg, speex), not part of this download.

On Windows they are the DLLs vgmstream's repository ships, unchanged, from its
ext_libs/dll-x64 at that release (built as its doc/BUILD-LIB.md says), beside
gameaudio.dll:
  libmpg123-0.dll              mpg123: GNU LGPL 2.1 (LGPL-2.1.txt)
  libvorbis.dll                libogg and libvorbis: BSD-3-Clause (ogg.txt, vorbis.txt)
  avcodec-vgmstream-63.dll, avformat-vgmstream-63.dll, avutil-vgmstream-61.dll,
  swresample-vgmstream-7.dll   FFmpeg, built for vgmstream: GNU LGPL 2.1 or later
                               (LGPL-2.1.txt)
  libcelt-0061.dll, libcelt-0110.dll  CELT 0.6.1 and 0.11.0: BSD-3-Clause (CELT.txt)
  libspeex-1.dll               speex: BSD-3-Clause (speex.txt)
Sources: https://github.com/vgmstream/vgmstream/tree/r2168/ext_libs and the
projects' own (doc/BUILD-LIB.md there names each version and how it was built).
