#!/usr/bin/env python3
"""Signs an Alpine package again with this build's key.

    resign-apk.py <package.apk> <private-key.rsa> <public-key-name>

The kernel package comes from another CI job, whose signing key is gone.
A package is three gzip streams: signature, control, data. The signature
covers the control stream, and the control stream holds the hash of the data.
"""
import gzip
import hashlib
import io
import re
import subprocess
import sys
import tarfile
import zlib


def stream_end(buf):
    """Length of the first gzip stream in buf."""
    d = zlib.decompressobj(31)
    d.decompress(buf)
    return len(buf) - len(d.unused_data)


apk, key, pub = sys.argv[1:]
raw = open(apk, "rb").read()
n = stream_end(raw)
old = tarfile.open(fileobj=io.BytesIO(gzip.decompress(raw[:n]) + bytes(1024))).getnames()[0]
m = re.match(r"\.SIGN\.(RSA|RSA256)\.", old)
if not m:
    sys.exit(f"unexpected first entry: {old}")
body = raw[n:]
c = stream_end(body)
control, data = body[:c], body[c:]

info = tarfile.open(fileobj=io.BytesIO(gzip.decompress(control) + bytes(1024))).extractfile(".PKGINFO").read().decode()
want = re.search(r"^datahash = (\w+)", info, re.M).group(1)
if hashlib.sha256(data).hexdigest() != want:
    sys.exit("the data does not match the hash in the package")

digest = {"RSA": "-sha1", "RSA256": "-sha256"}[m.group(1)]
sig = subprocess.run(["openssl", "dgst", digest, "-sign", key], input=control, stdout=subprocess.PIPE, check=True).stdout
t = tarfile.TarInfo(f".SIGN.{m.group(1)}.{pub}")
t.size = len(sig)
t.mode = 0o644
# no end-of-archive blocks: the next stream continues the same tar
tar = t.tobuf(tarfile.USTAR_FORMAT) + sig + bytes(-len(sig) % 512)
open(apk, "wb").write(gzip.compress(tar, mtime=0) + control + data)
print(f"signed {apk}: {old} -> {t.name}")
