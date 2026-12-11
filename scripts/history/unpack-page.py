#!/usr/bin/python3 -I
# The history plan's measurements (docs/plans/history.md, section 3; docs/history.md): the engine's chat page, unpacked
# from the engine's library file, where llama-server keeps each of the page's files gzipped, beside an ETag that is the
# sha256 of the gzipped bytes.
#
#   /usr/bin/python3 -I scripts/history/unpack-page.py LIBRARY OUT
#
# LIBRARY is the build's libllama-server-impl.dylib; OUT a folder. Every gzip stream in the library is unpacked, and a
# stream is kept when the sha256 of its gzipped bytes is one of the library's quoted ETags, so only the page's own files
# are taken. Each is named by what the page says of it: sw.js's precache list gives a name for each md5 it lists, and
# the rest (sw.js, its workbox file, the bundle's JavaScript and CSS, index.html, the manifest, build.json) are named by
# their own content. Written to OUT/gz/<path>, byte for byte as the engine sends it, and OUT/raw/<path>, unpacked.
# OUT/files.tsv: path, sha256 of the gzipped bytes (the engine's ETag), sha256 unpacked, size unpacked, size gzipped.
import hashlib, os, re, sys, zlib

lib, out = sys.argv[1], sys.argv[2]
data = open(lib, 'rb').read()
etags = set(m.decode() for m in re.findall(rb'"([0-9a-f]{64})"', data))
found = []
i = 0
while True:
    i = data.find(b'\x1f\x8b\x08', i)
    if i < 0:
        break
    d = zlib.decompressobj(31)
    try:
        raw = d.decompress(data[i:])
    except zlib.error:
        i += 1
        continue
    if not d.eof:
        i += 1
        continue
    gz = data[i:len(data) - len(d.unused_data)]
    if hashlib.sha256(gz).hexdigest() in etags:
        found.append((raw, gz))
        i += len(gz)
    else:
        i += 1

def start(raw, s):
    return raw.lstrip()[:len(s)] == s

sw = next(r for r, g in found if start(r, b'if(!self.define)'))
listed = {rev.decode(): url.decode() for url, rev in re.findall(rb'\{url:"([^"]+)",revision:"([0-9a-f]{32})"\}', sw)}
workbox = re.search(rb'define\(\["\./(workbox-[0-9a-f]+)"\]', sw).group(1).decode() + '.js'
names = []
for raw, gz in found:
    md5 = hashlib.md5(raw).hexdigest()
    if raw is sw:
        n = 'sw.js'
    elif md5 in listed:
        n = 'index.html' if listed[md5] == './' else listed[md5]
    elif start(raw, b'define(["exports"]'):
        n = workbox
    elif b'<!doctype html>' in raw[:400].lower():  # its md5 is not the list's: a comment is put above it after
        n = 'index.html'
    elif start(raw, b'{"name":"llama-ui"'):  # nor is the manifest's
        n = 'manifest.webmanifest'
    elif start(raw, b'{"version":"b'):
        n = 'build.json'
    else:
        n = None
    names.append(n)
index = found[names.index('index.html')][0]
for k, (raw, gz) in enumerate(found):  # the bundle's two files, which the list gives without an md5
    if names[k] is None:
        ext = 'css' if start(raw, b'@layer') else 'js'
        m = sorted(set(re.findall(r'(_app/immutable/[^"]+\.%s)"' % ext, index.decode())))
        names[k] = m[0] if len(m) == 1 else None
missing = [n for n in names if n is None]
if missing or len(set(names)) != len(names):
    sys.exit('unpack-page: %d files without a name, or a name twice' % len(missing))
os.makedirs(out, exist_ok=True)
with open(os.path.join(out, 'files.tsv'), 'w') as t:
    for n, (raw, gz) in sorted(zip(names, found)):
        for kind, b in (('raw', raw), ('gz', gz)):
            p = os.path.join(out, kind, n)
            os.makedirs(os.path.dirname(p), exist_ok=True)
            open(p, 'wb').write(b)
        t.write('%s\t%s\t%s\t%d\t%d\n' % (n, hashlib.sha256(gz).hexdigest(), hashlib.sha256(raw).hexdigest(), len(raw), len(gz)))
print('%d files, %d ETags in the library' % (len(found), len(etags)))
