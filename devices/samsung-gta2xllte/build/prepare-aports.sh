#!/bin/sh
# Makes linux-samsung-gta2xllte in a pmaports clone: the postmarketOS msm8953
# kernel package plus the patches and options in kernel/.
#   prepare-aports.sh <pmaports-dir> <repo-dir>
# Its own package name keeps updates from replacing it with the stock kernel.
set -eu
PMA="$1"; DEV="$2/devices/samsung-gta2xllte"
SRC="$PMA/device/community/linux-postmarketos-qcom-msm8953"
DST="$PMA/device/testing/linux-samsung-gta2xllte"

rm -rf "$DST"; cp -r "$SRC" "$DST"
mv "$DST/config-postmarketos-qcom-msm8953.aarch64" "$DST/config-samsung-gta2xllte.aarch64"
cp "$DEV"/kernel/*.patch "$DST/"
cat "$DEV/kernel/config-additions" >> "$DST/config-samsung-gta2xllte.aarch64"

python3 - "$DST" <<'PY'
import os, re, sys

dst = sys.argv[1]
apk = os.path.join(dst, "APKBUILD")
t = open(apk).read()


def sub(pattern, repl, flags=0):
    global t
    t, n = re.subn(pattern, lambda m: repl, t, count=1, flags=flags)
    if n != 1:
        sys.exit(f"APKBUILD changed upstream, no match: {pattern}")


patches = "".join(f"\t{p}\n" for p in sorted(os.listdir(dst)) if p.endswith(".patch"))
sub(r'^_flavor=.*$', '_flavor="samsung-gta2xllte"', re.M)
sub(r'^\tpmb:kconfigcheck-community\n', '', re.M)
sub(r'\tconfig-\$_flavor\.aarch64\n', '\tconfig-$_flavor.aarch64\n' + patches)
sub(r'(?<=\$srcdir/)config-\$_flavor\.\$arch" \.config\n',
    'config-$_flavor.$arch" .config\n\tmake ARCH="$_carch" LLVM=1 olddefconfig\n')
sub(r'sha512sums="[^"]*"', 'sha512sums=""', re.S)
open(apk, "w").write(t)
PY
echo "prepared: $DST"
