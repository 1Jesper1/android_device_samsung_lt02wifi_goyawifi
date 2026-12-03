# Samsung Galaxy Tab 3 7.0 Wi-Fi (SM-T210 / SM-T210R, lt02wifi): LineageOS 16.0

| | |
|---|---|
| SoC | Marvell PXA986 (PXA988 family), 2x Cortex-A9 @ 1.2 GHz |
| GPU | Vivante GC1000 (etnaviv + Mesa) |
| RAM | 1 GiB LPDDR2 |
| Storage | 8 GB eMMC, microSD |
| Display | 7" 1024x600 BOE LVDS via QuickLogic VX5B3D DSI bridge |
| Kernel | Linux 4.19 (device tree), `kernel/samsung/lt02wifi` |
| Status | **Experimental.** Boots to the UI; see Status below. |

Derived from the samsung-goya SM-T110 (goyawifi) tree, which shares the SoC and most of the
userspace (`hardware/marvell/pxa-common`).

## Status
Works: display and GPU, touch, adb, f2fs /data, fuel gauge readings, suspend.
Unreliable: Wi-Fi and Bluetooth fail on many boots (chip commands time out).
Broken: audio, cameras, sensors, GPS, backlight control not re-verified.
Workaround: the GPU MMU is flushed on every submit; MMU faults still occur at boot.

**Warnings**
- The kernel has no battery temperature charge cut-off. Do not charge unattended.
- Never flash bootloader or PIT. Back up EFS, KERNEL and RECOVERY first.
- Boot loop into recovery: S-Boot boots recovery while the u32 "valid_boot" at PARAM (p7) + 0x7F0010 is 0.
  Back up p7, then set it to 1. Our recovery does not do this yet.
- SELinux is permissive.

## Build
```
repo init -u https://github.com/LineageOS/android.git -b lineage-16.0
# local manifest: hardware/marvell/pxa-common from samsung-goya (see lineage.dependencies)
repo sync
. build/envsetup.sh
breakfast lt02wifi
mka recoveryimage   # first hardware test: flash to RECOVERY only
mka bacon
```

## Release builds: sign with your own keys
`mka bacon` signs with the public AOSP test-keys, so anyone can make an "update" your device accepts.
For anything you hand out, sign with private keys, as in the LineageOS signing guide:
```
# once: create keys in ~/.android-certs (keep them offline and backed up)
subject='/C=XX/ST=State/L=City/O=lt02wifi/OU=lt02wifi/CN=lt02wifi'
for k in releasekey platform shared media networkstack; do ./development/tools/make_key ~/.android-certs/$k "$subject"; done
# each release
mka target-files-package otatools
./build/tools/releasetools/sign_target_files_apks -o -d ~/.android-certs \
    $OUT/obj/PACKAGING/target_files_intermediates/*-target_files-*.zip signed-target_files.zip
./build/tools/releasetools/ota_from_target_files -k ~/.android-certs/releasekey \
    --block --backup=true signed-target_files.zip signed-ota_update.zip
```

## Blobs
The ROM ships firmware only (SD8787 Wi-Fi/BT, CODA7542 VPU). Pull it from your own stock firmware with
`./extract-files.sh <path to stock /system>` or `./extract-files.sh` (adb). This regenerates `vendor/samsung/lt02wifi`.

## Partitions
KERNEL p9 (12 MiB), RECOVERY p10 (12 MiB), SYSTEM p14, CACHE p15, USER p17 (f2fs), EFS p6.
Values come from the stock fstab and TWRP lt02. They need checking on each unit before the first flash.

## License
Original files: GPL-3.0-or-later (see LICENSE), following the samsung-goya tree they derive from.
