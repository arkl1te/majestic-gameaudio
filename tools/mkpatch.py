#!/usr/bin/env python3
# mkpatch.py VGMSTREAM_DIR: the changes patches/vgmstream.patch holds, made to a clean vgmstream
# checkout (for regenerating the patch after a new pin: run this, then `git diff` there). Why:
# Game Audio's Linux library carries every codec itself, built from pinned sources, as
# foobar2000's vgmstream component does with its DLLs, so it never depends on (or breaks with)
# the system's versions:
# - static mode (BUILD_STATIC) builds Ogg, Vorbis and speex from source too, as it does mpg123
#   and FFmpeg, even when the system has them;
# - everything position-independent (-fPIC), to go into a shared library: mpg123 --with-pic,
#   FFmpeg --enable-pic (speex and CELT have it; Ogg and Vorbis take CMAKE_POSITION_INDEPENDENT_CODE);
# - FFmpeg LGPL: no --enable-gpl (none of the parts vgmstream enables needs it), so nothing in
#   the library is GPL;
# - FFmpeg's own Opus decoder rather than the system's libopus (vgmstream's doc: "a decent
#   enough substitute"): libopus is never looked for, so its list gets "opus".
# - Ogg, Vorbis and speex fetched from Xiph's GitHub mirrors (the same commits): Xiph's GitLab
#   is down at times (502s seen), which would fail the build.
import sys, os
d = sys.argv[1]
def edit(rel, pairs):
    p = os.path.join(d, rel)
    s = open(p).read()
    for old, new in pairs:
        assert s.count(old) == 1, (rel, old)
        s = s.replace(old, new)
    open(p, 'w').write(s)

edit('cmake/dependencies/ogg.cmake', [
    ("\tif(NOT OGG_PATH)\n", "\tif(NOT OGG_PATH AND NOT BUILD_STATIC)\n"),
    ("\tif(OGG_PATH OR NOT OGG_FOUND)\n", "\tif(OGG_PATH OR BUILD_STATIC OR NOT OGG_FOUND)\n")])
edit('cmake/dependencies/vorbis.cmake', [
    ("\tif(NOT VORBIS_PATH)\n", "\tif(NOT VORBIS_PATH AND NOT BUILD_STATIC)\n"),
    ("\tif(VORBIS_PATH AND (OGG_PATH OR OGG_FOUND) OR NOT VORBISFILE_FOUND)\n",
     "\tif(VORBIS_PATH AND (OGG_PATH OR OGG_FOUND) OR BUILD_STATIC OR NOT VORBISFILE_FOUND)\n")])
edit('cmake/dependencies/speex.cmake', [
    ("\tif(NOT SPEEX_PATH)\n", "\tif(NOT SPEEX_PATH AND NOT BUILD_STATIC)\n"),
    ("\tif(SPEEX_PATH OR NOT Speex_FOUND)\n", "\tif(SPEEX_PATH OR BUILD_STATIC OR NOT Speex_FOUND)\n")])
edit('cmake/dependencies/mpg123.cmake', [
    ("\t\t\t\t--enable-static\n\t\t\t\t--disable-shared\n\t\t\t\tCC=",
     "\t\t\t\t--enable-static\n\t\t\t\t--disable-shared\n\t\t\t\t--with-pic\n\t\t\t\tCC=")])
edit('cmake/dependencies/ffmpeg.cmake', [
    ("\t\t\tpkg_check_modules(PC_OPUS QUIET opus>=1.1)\n\t\t\tif(PC_OPUS_FOUND)\n\t\t\t\tset(USE_FFMPEG_LIBOPUS ON)\n\t\t\tendif()\n",
     "\t\t\t# FFmpeg's own Opus decoder, not the system's libopus (Majestic's Game Audio)\n"),
    ("\t\t\t\t--enable-gpl\n\t\t\t\t--disable-version3\n",
     "\t\t\t\t--disable-gpl\n\t\t\t\t--disable-version3\n\t\t\t\t--enable-pic\n")])
for dep in ['ogg', 'vorbis', 'speex']:
    edit('cmake/dependencies/' + dep + '.cmake', [
        ('GIT_REPOSITORY https://gitlab.xiph.org/xiph/' + dep + '\n',
         'GIT_REPOSITORY https://github.com/xiph/' + dep + '\n')])
print("patched", d)
