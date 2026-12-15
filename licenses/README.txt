Game Audio for Majestic Media Player: licenses
===============================================

Game Audio itself is under the ISC license (Game-Audio.txt).

vgmstream (release r2168) is built into Game Audio's library: ISC-style license
(vgmstream.txt; it also covers the decoders vgmstream carries in its source).
Source: https://github.com/vgmstream/vgmstream/tree/r2168

Its codecs, the same on Linux and Windows:
  mpg123                       GNU LGPL 2.1 (mpg123.txt, LGPL-2.1.txt)
  libogg and libvorbis         BSD-3-Clause (ogg.txt, vorbis.txt)
  FFmpeg, only the decoders    GNU LGPL 2.1 or later (FFmpeg.txt, LGPL-2.1.txt;
  vgmstream uses               FFmpeg.txt's COPYING.LGPLv2.1 is LGPL-2.1.txt), built
                               without its GPL parts
  speex                        BSD-3-Clause (speex.txt)
  CELT 0.6.1 and 0.11.0        BSD-3-Clause (CELT.txt)

On Linux they are built into gameaudio.so, from these sources (vgmstream's
static build, as Game Audio's tools/vgmstream.sh and patches/vgmstream.patch
make it):
  mpg123 1.33.7                https://downloads.sourceforge.net/mpg123/mpg123-1.33.7.tar.bz2
  libogg                       https://github.com/xiph/ogg/tree/fa80aae9d50096160f2b56ada35527d7aee3f746
  libvorbis                    https://github.com/xiph/vorbis/tree/2eac96b03ff67953354cb0a649c08aa3a23267ef
  FFmpeg 9.0.2                 https://github.com/FFmpeg/FFmpeg/tree/n9.0.2
  speex 1.2.1                  https://github.com/xiph/speex/tree/Speex-1.2.1
  CELT                         https://downloads.xiph.org/releases/celt/celt-0.6.1.tar.gz
                               https://downloads.xiph.org/releases/celt/celt-0.11.0.tar.gz
mpg123 and FFmpeg are under the LGPL, which lets you use other versions of them
with Game Audio: its complete source and build script are at
https://github.com/arkl1te/majestic-gameaudio (build.sh), so you can rebuild
gameaudio.so with the versions you choose.

On Windows they are the DLLs vgmstream's repository ships, unchanged, from its
ext_libs/dll-x64 at that release (built as its doc/BUILD-LIB.md says), beside
gameaudio.dll, and you may replace any of them with another build:
  libmpg123-0.dll              mpg123
  libvorbis.dll                libogg and libvorbis
  avcodec-vgmstream-63.dll, avformat-vgmstream-63.dll, avutil-vgmstream-61.dll,
  swresample-vgmstream-7.dll   FFmpeg
  libcelt-0061.dll, libcelt-0110.dll  CELT 0.6.1 and 0.11.0
  libspeex-1.dll               speex
Sources: https://github.com/vgmstream/vgmstream/tree/r2168/ext_libs and the
projects' own (doc/BUILD-LIB.md there names each version and how it was built).
