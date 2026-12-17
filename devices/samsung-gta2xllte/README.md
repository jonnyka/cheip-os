# Samsung Galaxy Tab A 10.5 LTE (`samsung-gta2xllte`)

SM-T595, Snapdragon 450 (SDM450, msm8953 family), Adreno 506, 3 GB RAM,
1200x1920 screen, 64-bit (`aarch64`).

Status: **port**. Screen, touch, GPU, Wi-Fi, USB and the battery level work on the tablet.

## Files

| Path | Use |
|---|---|
| `kernel/*.patch` | Panel supply, touchscreen, panel fixes and the device tree, on top of the postmarketOS msm8953 kernel |
| `kernel/config-additions` | Kernel options added to the postmarketOS config |
| `build/prepare-aports.sh` | Makes `linux-samsung-gta2xllte` from the pmaports msm8953 kernel package |
| `build.sh` | Builds the kernel and device packages |
| `device-samsung-gta2xllte/` | postmarketOS device package |
| `pkg/` | `cheip-device-samsung-gta2xllte`, the interface scale and the start-up services |

## Start-up

lk2nd sits in `boot` and reads `extlinux.conf` from the image in `userdata`.
There is no separate `boot.img`. The build in
`.github/workflows/lk2nd-gta2xllte.yml` adds `lk/cheip-sd.patch`.

## Firmware

No vendor files are in this folder. `msm-firmware-loader` mounts the tablet's
own firmware partitions read-only. The device package links the Wi-Fi
calibration file from `vendor`, so `vendor` has to stay on the tablet.

## Battery and charging

The S2MU004 charger charges on the settings the bootloader leaves. There is no
Linux driver for it. Its fuel gauge has the same registers as the S2MU005 one,
so the mainline `s2mu005-battery` driver reads it. Checked on the tablet at 99 %,
not yet while it runs down.

## Modem

The modem is disabled in the device tree. `rmtfs` writes to the partitions
that hold the IMEI. Back up `efs`, `modemst1`, `modemst2`, `fsg` and
`persist` before turning the modem on.

## Credits

The device tree and the drivers come from
[m8l8th814n-eng](https://github.com/m8l8th814n-eng/gta2xllte-gta2xlwifi-msmdrm-Samsung-Galaxy-Tab-A-2018-)
(GPL-2.0-only).
