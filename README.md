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

It needs git, Nim 2.2 and cmake; on Linux mpg123, libvorbis, FFmpeg and speex
(vgmstream's codecs); on Windows Visual Studio. `deps.lock` pins what it fetches:
vgmstream, and the plugin interface's Nim side from Majestic's repository.
Cloned into a Majestic checkout as `plugins/gameaudio`, it builds against that
checkout's interface instead, and `make run` there loads it.

ISC license (LICENSE); vgmstream and its codecs: see `licenses/README.txt`.
