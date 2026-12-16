#!/bin/sh
# Sets up pmbootstrap on a GitHub Actions runner and exports WORK and APORTS.
set -eu
sudo apt-get update -qq
sudo apt-get install -y -qq git openssl python3 kpartx xz-utils zstd cpio
git clone --depth 1 https://gitlab.postmarketos.org/postmarketOS/pmbootstrap.git "$HOME/pmbootstrap"
mkdir -p "$HOME/.local/bin"
ln -s "$HOME/pmbootstrap/pmbootstrap.py" "$HOME/.local/bin/pmbootstrap"
echo "$HOME/.local/bin" >> "$GITHUB_PATH"
export PATH="$HOME/.local/bin:$PATH"
sudo modprobe loop || true
yes "" | pmbootstrap init || true
pmbootstrap config user cheip
pmbootstrap config hostname cheip-os
# Cheip OS runs on OpenRC
pmbootstrap config service_manager openrc
echo "WORK=$(pmbootstrap config work)" >> "$GITHUB_ENV"
echo "APORTS=$(pmbootstrap config aports)" >> "$GITHUB_ENV"
