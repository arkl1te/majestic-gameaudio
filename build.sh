#!/usr/bin/env bash
# Builds Game Audio's plugin library beside its manifest: gameaudio.so on Linux,
# gameaudio.dll on Windows (Git Bash, MSVC; vgmstream's codec DLLs copied beside it).
#   ./build.sh          fetch the pinned dependencies (deps.lock), build vgmstream, the library
#   ./build.sh dist     then the release folder and zip in dist/ (manifest, library, licenses)
# The plugin interface's Nim side (sdk/) comes from Majestic Media Player: the player
# tree's own when this folder is its plugins/gameaudio, else the commit deps.lock pins;
# MMP_SDK names another. NIM names the compiler (nim), NIMFLAGS adds flags (the
# player's make asan). Needs git, nim and cmake; on Linux autotools, pkg-config and nasm
# too (vgmstream's codecs are built from source into the library: tools/vgmstream.sh);
# on Windows Visual Studio. MMP_REQUIRE_VGMSTREAM: a failed vgmstream build stops the
# build (CI) instead of leaving its formats out.
set -euo pipefail
cd "$(dirname "$0")"
ID=gameaudio
NIM=${NIM:-nim}

# What tools/vgmstream.sh reports through (the player's progress bars there).
pb_log() { echo "$*" >&2; }
pb_task() { echo "  $1: ${3:-}" >&2; }
pb_close_task() { :; }
pb_finish() { echo "$*" >&2; }

# fetch NAME URL COMMIT [PATH...]: vendor/NAME at COMMIT (only PATHs, when given).
fetch() {
  local name=$1 url=$2 rev=$3 dir=vendor/$1
  shift 3
  if [[ -d $dir/.git && $(git -C "$dir" rev-parse HEAD 2>/dev/null) == "$rev" ]]; then return; fi
  echo "Fetching $name @ ${rev:0:7}" >&2
  rm -rf "$dir"
  git init -q "$dir"
  git -C "$dir" remote add origin "$url"
  # Git Bash would turn a pattern like /sdk/ into a Windows path: not here.
  if (( $# )); then MSYS_NO_PATHCONV=1 git -C "$dir" sparse-checkout set --no-cone "$@"; fi
  git -C "$dir" fetch -q --depth 1 origin "$rev"
  git -C "$dir" -c advice.detachedHead=false checkout -q FETCH_HEAD
}

deps() {
  local name url rev paths
  mkdir -p vendor
  while read -r name url rev paths; do
    [[ -z $name || $name == \#* ]] && continue
    if [[ $name == majestic ]]; then
      [[ -n ${MMP_SDK:-} || -f ../../sdk/mmpsdk.nim ]] && continue  # an SDK at hand
    fi
    # shellcheck disable=SC2086
    fetch "$name" "$url" "$rev" $paths
  done < deps.lock
}

sdk_dir() {
  if [[ -n ${MMP_SDK:-} ]]; then echo "$MMP_SDK"
  elif [[ -f ../../sdk/mmpsdk.nim ]]; then (cd ../../sdk && pwd)
  else echo "$PWD/vendor/majestic/sdk"
  fi
}

build() {
  deps
  # shellcheck source=tools/vgmstream.sh
  source tools/vgmstream.sh
  build_vgmstream
  local sdk flags=(-d:release --app:lib --noMain -d:useMalloc -d:noSignalHandler --hints:off --skipParentCfg)
  sdk=$(sdk_dir)
  echo "Building $ID against the SDK in $sdk" >&2
  if [[ ${OS:-} == Windows_NT ]]; then
    # A Nim cache of its own: every plugin's main module is lib.nim.
    "$NIM" c --cc:vcc "${flags[@]}" --path:"$(cygpath -w "$sdk")" \
      --nimcache:"$(cygpath -w "$HOME/nimcache/mmp-plugin-${ID}_r")" ${NIMFLAGS:-} -o:"$ID.dll" src/lib.nim
    if [[ -f vendor/vgmstream-build/link.txt ]]; then cp "${VGM_DLLS[@]/#/$VGM_DLL_DIR/}" .; fi
  else
    # Only mmp_plugin_init shown (the SDK's version script).
    "$NIM" c "${flags[@]}" --path:"$sdk" --passC:-fvisibility=hidden \
      --passL:-Wl,--version-script="$sdk/exports.map" \
      --nimcache:"${XDG_CACHE_HOME:-$HOME/.cache}/nim/mmp-plugin-${ID}_r" ${NIMFLAGS:-} -o:"$ID.so" src/lib.nim
    # The codecs built in carry their symbols: 17 MB, 7 without (unless NIMFLAGS asks for a
    # debugger's: the player's make asan).
    if [[ ${NIMFLAGS:-} != *debugger* ]] && command -v strip >/dev/null; then strip --strip-unneeded "$ID.so"; fi
  fi
}

# vgmstream's codec DLLs on Windows: from its repository (ext_libs), linked through
# import libraries tools/vgmstream.sh makes, loaded from the plugin's folder.
VGM_DLLS=(libmpg123-0.dll libvorbis.dll avcodec-vgmstream-63.dll avformat-vgmstream-63.dll
          avutil-vgmstream-61.dll swresample-vgmstream-7.dll libcelt-0061.dll libcelt-0110.dll
          libspeex-1.dll)
VGM_DLL_DIR=vendor/vgmstream/ext_libs/dll-x64

# sevenzip ARGS...: 7-Zip, on the PATH or where its installer puts it (Windows).
sevenzip() {
  local c
  for c in 7z 7za "${PROGRAMFILES:-C:/Program Files}/7-Zip/7z.exe"; do
    if command -v "$c" >/dev/null 2>&1 || [[ -x $c ]]; then "$c" "$@"; return; fi
  done
  echo "7-Zip not found: install it (https://7-zip.org)" >&2
  return 1
}

dist() {
  local version os dir lib
  version=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' manifest.json)
  if [[ ${OS:-} == Windows_NT ]]; then os=windows-x64; lib=$ID.dll; else os=linux-x86_64; lib=$ID.so; fi
  dir=dist/$ID
  rm -rf dist
  mkdir -p "$dir/licenses"
  cp manifest.json "$lib" "$dir/"
  cp LICENSE "$dir/licenses/Game-Audio.txt"
  cp licenses/*.txt "$dir/licenses/"  # vgmstream's and its codecs' (built in on Linux, DLLs on Windows)
  if [[ ${OS:-} == Windows_NT ]]; then cp "${VGM_DLLS[@]}" "$dir/"; fi
  (cd dist && if [[ ${OS:-} == Windows_NT ]]; then sevenzip a -bso0 "majestic-$ID-$version-$os.zip" "$ID"
              else zip -qr "majestic-$ID-$version-$os.zip" "$ID"; fi)
  echo "Made dist/majestic-$ID-$version-$os.zip" >&2
}

case "${1:-build}" in
  build) build ;;
  dist)  build; dist ;;
  *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
