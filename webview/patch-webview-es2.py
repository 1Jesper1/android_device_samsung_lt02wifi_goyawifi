"""WebView 158.0.8127.92 patches for the LT02 (ES2-only Vivante GC1000).

1. InitializeGLContext sets allow_es_version_fallback=false; without a successful info context WebView
draws everything in software, so WebGL never shows. The 4-byte store is replaced by nop.w.
2. (--webgl) Block list rule 76 disables WebGL on Android without GPU reset notification. Its feature
count is set to 0; rules 96/108 (no GPU raster / accelerated 2D canvas on Vivante) stay in force.
Needs the robust Mesa and the GPU reset kernel, so a hung shader only loses the context.
Usage: python -I patch-webview-es2.py [--webgl] in.apk out.apk   (then sign out.apk again)
"""
import hashlib, struct, sys, zipfile, zlib

LIB = 'lib/armeabi-v7a/libwebviewchromium.so'
SHA = '53f59144636db2f94170ff865951998ac66f19be121792e7f6541e7fb5902975'  # unpatched library
PATCHES = [(0x2df95fa, bytes.fromhex('8df84000'), bytes.fromhex('aff30080'))]
RULE76 = (0x4f3e214, bytes.fromhex('01000000'), bytes.fromhex('00000000'))

args = sys.argv[1:]
if '--webgl' in args:
    args.remove('--webgl')
    PATCHES.append(RULE76)
src, dst = args
apk = bytearray(open(src, 'rb').read())
with zipfile.ZipFile(src) as z:
    info = z.getinfo(LIB)
    assert info.compress_type == zipfile.ZIP_STORED and not info.flag_bits & 8
    lib = z.read(LIB)
digest = hashlib.sha256(lib).hexdigest()
assert digest == SHA, 'different WebView library: ' + digest
for off, old, new in PATCHES:
    assert lib[off:off + len(old)] == old, (hex(off), lib[off - 8:off + 8].hex())
if RULE76 in PATCHES:   # the word before the count points at the feature list [accelerated_webgl]
    entry = RULE76[0] - 12
    assert struct.unpack_from('<I', lib, entry)[0] == 76
    text, features = struct.unpack_from('<II', lib, entry + 4)
    assert lib[text:].startswith(b'WebGL is disabled on Android unless')
    assert struct.unpack_from('<I', lib, features)[0] == 1

local = info.header_offset
name_len, extra_len = struct.unpack_from('<HH', apk, local + 26)
data = local + 30 + name_len + extra_len
assert apk[data:data + len(lib)] == lib
for off, old, new in PATCHES:
    apk[data + off:data + off + len(new)] = new
crc = struct.pack('<I', zlib.crc32(apk[data:data + len(lib)]))
apk[local + 14:local + 18] = crc

end = apk.rfind(b'PK\x05\x06')
count, = struct.unpack_from('<H', apk, end + 10)
pos, = struct.unpack_from('<I', apk, end + 16)
for _ in range(count):
    n, e, c = struct.unpack_from('<HHH', apk, pos + 28)
    if apk[pos + 46:pos + 46 + n] == LIB.encode():
        apk[pos + 16:pos + 20] = crc
        break
    pos += 46 + n + e + c
else:
    raise SystemExit('central directory entry not found')
open(dst, 'wb').write(apk)
with zipfile.ZipFile(dst) as z:
    out = z.read(LIB)   # read() also checks the CRC
    assert all(out[off:off + len(new)] == new for off, old, new in PATCHES)
print('patched %d place(s)' % len(PATCHES))
