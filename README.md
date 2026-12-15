# Game Audio

A plugin for [Majestic Media Player](https://github.com/arkl1te/majestic-media-player):
the game audio formats [vgmstream](https://github.com/vgmstream/vgmstream) plays
(CRI ADX/HCA, Nintendo BRSTM/BCSTM/DSP, FSB, Wwise, XMA...), looped and faded as
set in Options > Game Audio.

Majestic's releases bundle it. To build it yourself:

```
./build.sh          # gameaudio.so (Linux) or gameaudio.dll (Windows, Git Bash)
./build.sh dist     # and the release zip in dist/
```

It needs git, Nim 2.2 and cmake; on Linux autotools, pkg-config and nasm too; on
Windows Visual Studio. `deps.lock` pins what it fetches: vgmstream, and the plugin
interface's Nim side from Majestic's repository. On Linux vgmstream's codecs
(mpg123, Ogg, Vorbis, speex, CELT and FFmpeg's few parts it uses) are built from
their sources into the library, so it doesn't depend on the system's versions;
on Windows they're the DLLs vgmstream ships, beside it.
Cloned into a Majestic checkout as `plugins/gameaudio`, it builds against that
checkout's interface instead, and `make run` there loads it.

ISC license (LICENSE); vgmstream and its codecs: see `licenses/README.txt`.
