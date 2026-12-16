#!/bin/sh
# Builds the kernel and device packages of the Galaxy Tab A 10.5 LTE.
#   build.sh <pmaports-dir> <repo-dir>
# pmbootstrap must be installed and initialised. Contains no vendor files.
set -eu
PMA="$1"; REPO="$2"; DEV="$REPO/devices/samsung-gta2xllte"
sh "$DEV/build/prepare-aports.sh" "$PMA" "$REPO"
rm -rf "$PMA/device/testing/device-samsung-gta2xllte"
cp -r "$DEV/device-samsung-gta2xllte" "$PMA/device/testing/"
pmbootstrap config device samsung-gta2xllte
pmbootstrap checksum linux-samsung-gta2xllte device-samsung-gta2xllte
pmbootstrap -y build --arch aarch64 linux-samsung-gta2xllte device-samsung-gta2xllte
