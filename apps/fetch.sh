#!/bin/sh
# Download the bundled apps (not stored in git) and unpack VLC's libraries. Run before building.
set -e
cd "$(dirname "$0")"
get() { [ -f "$1" ] || curl -fL -o "$1" "$2"; echo "$3  $1" | sha256sum -c -; }
get FDroid.apk      https://f-droid.org/repo/org.fdroid.fdroid_2000053.apk           dac55a0d17b1edf7e7286b48cfbd70c7c52fbb32a00af062c68830a437c47959
get NewPipe.apk     https://github.com/TeamNewPipe/NewPipe/releases/download/v0.29.3/NewPipe_v0.29.3.apk 0ab2b9b5103bd3173cb4540f9a2fe660d93a44ac17254e7d13b26d1d8f012192
get AuroraStore.apk https://f-droid.org/repo/com.aurora.store_76.apk                 fd9c75d90d0f4a7c132b9b4a5a2cf1992a45e03b8d8ff988b7dcfbc0db2c4d11
get VLC.apk         https://f-droid.org/repo/org.videolan.vlc_13070205.apk           e8ff40c4a1ebc377ec32e22aec69b617c5b25677c1b4735c06b96322257f1aa8
get Magisk.apk      https://github.com/topjohnwu/Magisk/releases/download/v31.1/Magisk-v31.1.apk 89cefac0a318afa39fb3880c45c87b036c05bc1ebf02a7a715b7f8d7c26ac6e7
mkdir -p vlc-lib magisk-lib
unzip -o -q -j Magisk.apk 'lib/armeabi-v7a/*' -d magisk-lib
unzip -o -q -j VLC.apk 'lib/armeabi-v7a/*' -d vlc-lib
