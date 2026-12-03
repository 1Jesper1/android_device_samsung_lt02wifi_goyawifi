#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Make the recovery ramdisk fit the 12 MiB RECOVERY partition.

Reads the build's xz-compressed newc cpio, drops tools this tablet cannot use
(no dynamic partitions, so no fastbootd; no EROFS tools or editor needed) and
recompresses with the ARM-Thumb filter (host xz, the prebuilt one lacks BCJ).
"""
import subprocess
import sys

XZ = '/usr/bin/xz'
DROP = {
    'system/bin/fastbootd',
    'system/bin/nano',
    'system/bin/mkfs.erofs',
    'system/bin/fsck.erofs',
    'system/bin/dump.erofs',
    'system/bin/sload_f2fs',
}


def entries(data):
    off = 0
    while off < len(data):
        head = data[off:off + 110]
        assert head[:6] in (b'070701', b'070702'), 'not a newc cpio at %d' % off
        size = int(head[54:62], 16)
        namesize = int(head[94:102], 16)
        name = data[off + 110:off + 110 + namesize - 1].decode()
        body = (off + 110 + namesize + 3) & ~3
        end = (body + size + 3) & ~3
        yield name, data[off:end]
        if name == 'TRAILER!!!':
            return
        off = end


def main(src, dst):
    data = subprocess.run([XZ, '-dc', src], check=True, stdout=subprocess.PIPE).stdout
    out, dropped = [], set()
    for name, raw in entries(data):
        if name in DROP:
            dropped.add(name)
        else:
            out.append(raw)
    cpio = b''.join(out)
    cpio += b'\0' * (-len(cpio) % 512)
    packed = subprocess.run(
        [XZ, '-c', '--check=crc32', '--armthumb', '--lzma2=preset=9e,dict=32MiB'],
        input=cpio, check=True, stdout=subprocess.PIPE).stdout
    with open(dst, 'wb') as f:
        f.write(packed)
    print('recovery ramdisk trimmed: dropped %d files, %d bytes' % (len(dropped), len(packed)))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
