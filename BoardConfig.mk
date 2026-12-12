# SPDX-License-Identifier: GPL-3.0-or-later
#
# BoardConfig for Samsung Galaxy Tab 3 Lite 7.0 (SM-T110 / goyawifi)
# SoC: Marvell PXA986 (PXA988 family, dual Cortex-A9 r3p0)
# Kernel: Linux 4.19.325 LTS

# Bring-up switch (LT02_BRINGUP): SELinux permissive + insecure ADB while true
include device/samsung/goyawifi/bringup.mk

# LineageOS 20.0: vendor-goyawifi still installs its ELF blobs (HALs, libs)
# with PRODUCT_COPY_FILES. Allowed for bring-up; converting them to
# cc_prebuilt_* modules is a follow-up.
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true

# Architecture
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a9

# Platform
TARGET_BOARD_PLATFORM := pxa988
TARGET_BOOTLOADER_BOARD_NAME := PXA986
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true
TARGET_USES_64_BIT_BINDER := true

# Inline Kernel Build
TARGET_KERNEL_SOURCE := kernel/samsung/goyawifi
TARGET_KERNEL_CONFIG := goyawifi_android_defconfig
TARGET_KERNEL_ARCH := arm
# A17 clang (r596125) builds a kernel that hangs 4.7 s into boot; keep the compiler 20.0 used.
TARGET_KERNEL_CLANG_VERSION := r450784d
BOARD_KERNEL_IMAGE_NAME := zImage
# 20.0 builds the kernel with clang. Its default LLVM binutils (LLVM=1
# LLVM_IAS=1, ld.lld) fail on this 4.19 ARM tree (clang's assembler rejects
# -Wa,-mfpu=softvfp+vfp and some entry-common.S instructions), so use the
# GCC 4.9 binutils. Their default ld is gold, which cannot parse the OVERLAY
# in arch/arm/kernel/vmlinux.lds, so use BFD ld (standalone build OK).
TARGET_KERNEL_LLVM_BINUTILS := false
# A17 vendor/lineage always passes LLVM=1 and no CROSS_COMPILE; later make variables win.
LT02_KERNEL_GCC := $(abspath prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9)/bin/arm-linux-androideabi-
TARGET_KERNEL_ADDITIONAL_FLAGS := CROSS_COMPILE=$(LT02_KERNEL_GCC) LLVM_IAS=0 LD=$(LT02_KERNEL_GCC)ld.bfd \
    AR=$(LT02_KERNEL_GCC)ar NM=$(LT02_KERNEL_GCC)nm OBJCOPY=$(LT02_KERNEL_GCC)objcopy \
    OBJDUMP=$(LT02_KERNEL_GCC)objdump STRIP=$(LT02_KERNEL_GCC)strip
# ro.product.first_api_level=28 (device.mk) duplicates the build default 10000; the later one wins at boot.
# The A17 prebuilt xz has no ARM BCJ filter, which the xz zImage needs (build host xz).
TARGET_KERNEL_ADDITIONAL_FLAGS += LT02_XZ=/usr/bin/xz
BUILD_BROKEN_DUP_SYSPROP := true
# vendor/lineage would otherwise append LD=ld.lld after the flags above.
KERNEL_CC := CC="clang" LD=$(LT02_KERNEL_GCC)ld.bfd
TARGET_KERNEL_DTB := pxa986-samsung-goyawifi.dtb

# Boot Image & Custom S-Boot FDT-Tail Packer
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_RAMDISK_OFFSET := 0x01000000
BOARD_SECOND_OFFSET := 0x00f00000
BOARD_TAGS_OFFSET := 0x00000100
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_CMDLINE := quiet loglevel=0 vt.global_cursor_default=0 fbcon=map:1 panic=5 printk.devkmsg=on firmware_class.path=/vendor/firmware androidboot.hardware=pxa988 androidboot.boot_devices=soc/d4200000.axi/d4281000.sdh
ifeq ($(LT02_BRINGUP),true)
BOARD_KERNEL_CMDLINE += androidboot.selinux=permissive
endif
BOARD_CUSTOM_BOOTIMG := true
BOARD_CUSTOM_BOOTIMG_MK := device/samsung/goyawifi/bootimg/custom_bootimg.mk

# Partitions (verified from the SM-T110 PIT via heimdall print-pit)
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USES_MKE2FS := true
TARGET_COPY_OUT_VENDOR := system/vendor
BOARD_BOOTIMAGE_PARTITION_SIZE := 16777216
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 16777216
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1594884096
BOARD_CACHEIMAGE_PARTITION_SIZE := 360710144
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_PARTITION_SIZE := 5509201920
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_FLASH_BLOCK_SIZE := 131072
TARGET_RECOVERY_FSTAB := device/samsung/goyawifi/rootdir/etc/fstab.pxa988

# Graphics (Open-source Mesa3D etnaviv + gbm_gralloc + drm_hwcomposer in Phase 3)
TARGET_SCREEN_WIDTH := 600
TARGET_SCREEN_HEIGHT := 1024
SF_PRIMARY_DISPLAY_ORIENTATION := 270
TARGET_USES_HWC2 := true
NUM_FRAMEBUFFER_SURFACE_BUFFERS := 3
USE_OPENGL_RENDERER := true
# A17 libui drops gralloc 2/3 when the device API level is >= 36 (flag
# require_gralloc4_or_newer). Our only mapper is the legacy mapper@2.0/2.1
# passthrough HAL (gralloc.pxa988), so keep the Gralloc2/3 fallback in libui.
$(call soong_config_set_bool,libui,legacy_gralloc,true)

# Wi-Fi (Upstream mwifiex_sdio via cfg80211/nl80211)
BOARD_WPA_SUPPLICANT_DRIVER := NL80211
WPA_SUPPLICANT_VERSION := VER_0_8_X
BOARD_HOSTAPD_DRIVER := NL80211
WIFI_HIDL_FEATURE_DISABLE_AP_MAC_RANDOMIZATION := true

# Bluetooth (Upstream btmrvl_sdio via hci0)
BOARD_HAVE_BLUETOOTH := true

# Audio
BOARD_USES_ALSA_AUDIO := true
USE_XML_AUDIO_POLICY_CONF := 1

# VINTF (Non-Treble Legacy Mode)
DEVICE_MANIFEST_FILE := device/samsung/goyawifi/manifest.xml

# Dexpreopt: Pre-optimize boot image, system server, and system apps
WITH_DEXPREOPT := true
WITH_DEXPREOPT_BOOT_IMG_AND_SYSTEM_SERVER_ONLY := false
WITH_DEXPREOPT_DEBUG_INFO := false
# A17 does not fit the 1438 MB SYSTEM partition as ext4: compressed EROFS.
# The 4.19 kernel has the old staging EROFS driver, so use the legacy on-disk format.
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_EROFS_COMPRESSOR := lz4hc,9
BOARD_EROFS_USE_LEGACY_COMPRESSION := true
BOARD_EROFS_COMPRESS_HINTS := device/samsung/goyawifi/erofs_compress_hints.txt

# Charger (LPM off-mode charging) & Recovery UI pixel format
BOARD_CHARGER_ENABLE_SUSPEND := true
BOARD_CHARGER_DISABLE_INIT_BLANK := true
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_DEFAULT_ROTATION := ROTATION_LEFT

# SELinux
BOARD_SEPOLICY_DIRS += device/samsung/goyawifi/sepolicy

# Common Marvell PXA platform rules
-include hardware/marvell/pxa-common/BoardConfigCommon.mk

TARGET_OTA_ASSERT_DEVICE := goya,goyawifi,goya3g

# One boot, system and recovery partition each: Android 17 defaults AB_OTA_UPDATER to true.
AB_OTA_UPDATER := false

# Device props (PRODUCT_PROPERTY_OVERRIDES / PRODUCT_VENDOR_PROPERTIES) go to vendor/build.prop,
# which loads after system/build.prop and overrides it (e.g. dalvik.vm.dex2oat-Xmx).
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true

# Recovery ramdisk is 19 MB raw: gzip 9.7 MB makes recovery.img 14.8 MB > 12 MiB; xz 6.1 MB fits.
# Kernel has CONFIG_RD_XZ=y. Also applies to the boot ramdisk.
BOARD_RAMDISK_USE_XZ := true

# / is read-only on 13: EFS is mounted at /mnt/vendor/efs, /efs kept as a symlink
BOARD_ROOT_EXTRA_SYMLINKS := /mnt/vendor/efs:/efs
# Android 17 aconfigd needs /metadata; there is no such partition (tmpfs, init.pxa988.rc)
BOARD_ROOT_EXTRA_FOLDERS += metadata

# Backlight node is vx5b3d-backlight: not in the light HAL name list, so let it scan
$(call soong_config_set_bool,lineagelight,scan_for_backlight_devices,true)

# Boot animation: four quarter-turn steps at 2 fps, interruptible, no outro.
# On the SM-T210 (same screen and GPU) this boots ~28 s faster than the stock
# 60 fps one; not measured on this device. Made with
# bootanimation/make-bootanim.py. Path is relative to the top of the tree. The
# zip is not a declared build input: after changing it, delete the built copy.
TARGET_BOOTANIMATION := device/samsung/goyawifi/bootanimation/bootanimation.zip
