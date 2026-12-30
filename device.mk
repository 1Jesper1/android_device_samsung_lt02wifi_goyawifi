# SPDX-License-Identifier: GPL-3.0-or-later
#
# Device configuration for Samsung Galaxy Tab 3 7.0 Wi-Fi (SM-T210 / lt02wifi)

# Power hints (touch and launch boost)
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/configs/power/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

# Screen & Density
PRODUCT_AAPT_CONFIG := normal large xlarge mdpi hdpi
PRODUCT_AAPT_PREF_CONFIG := mdpi
# PRODUCT_ (not DEVICE_) so that these win over the vendor/lineage tablet overlays
PRODUCT_PACKAGE_OVERLAYS += device/samsung/lt02wifi/overlay

# Wi-Fi only tablet (no RIL / telephony)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.radio.noril=true \
    ro.carrier=unknown

# Bring-up switch (LT02_BRINGUP), shared with BoardConfig.mk
include device/samsung/lt02wifi/bringup.mk

# ADB: left to the LineageOS defaults (off until enabled in Developer options,
# and each computer must be allowed on the tablet).

# System properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.product.first_api_level=28 \
    ro.sf.lcd_density=160 \
    ro.surface_flinger.primary_display_orientation=ORIENTATION_270 \
    ro.sf.hwrotation=270 \
    ro.minui.default_rotation=ROTATION_LEFT \
    ro.opengles.version=131072 \
    hwc.drm.device=/dev/dri/card1 \
    wifi.interface=wlan0 \
    ro.config.zram=true

# No stretch overscroll (frameworks/base EdgeEffect): saves an offscreen redraw at list ends
PRODUCT_SYSTEM_PROPERTIES += \
    ro.config.no_stretch_overscroll=true

# Low-RAM, ART/dexopt, LMKD, and Dalvik heap optimizations (~962 MiB usable RAM + 96 MiB CMA)
$(call inherit-product, device/samsung/lt02wifi/lowram.mk)

# Health HAL & Off-mode charger (standard 4.19 power_supply; TODO(lt02): SMB358 charger + STC3115 gauge drivers)
PRODUCT_PACKAGES += \
    android.hardware.health-service.example \
    charger_res_images

# ConfigStore & Gatekeeper/Keymaster (software fallback for Non-Treble)
PRODUCT_PACKAGES += \
    android.hardware.gatekeeper@1.0-service.software \
    android.hardware.security.keymint-service

# USB HAL: LineageOS basic HAL reports one fixed device-mode (UFP/sink) port.
# The example HAL only scans /sys/class/typec (absent here), so UsbManager had
# no ports, Settings saw DATA_ROLE_NONE and greyed out every USB option.
PRODUCT_PACKAGES += \
    android.hardware.usb-service.basic

# Camera app
PRODUCT_PACKAGES += \

# Rootdir & Init scripts
PRODUCT_PACKAGES += \
    fstab.pxa988 \
    init.pxa988.rc \
    init.pxa988.usb.rc \
    init.lt02wifi.rc \
    init.recovery.pxa988.rc \
    ueventd.pxa988.rc \
    init.lt02wifi.wifi_bt.sh

# Input keylayouts & touchscreen IDC
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/configs/keylayout/gpio-keys.kl:system/usr/keylayout/gpio-keys.kl \
    device/samsung/lt02wifi/configs/keylayout/88pm80x_on.kl:system/usr/keylayout/88pm80x_on.kl \
    device/samsung/lt02wifi/configs/keylayout/Zinitix_Capacitive_TouchScreen.kl:system/usr/keylayout/Zinitix_Capacitive_TouchScreen.kl \
    device/samsung/lt02wifi/configs/idc/Zinitix_Capacitive_TouchScreen.idc:system/usr/idc/Zinitix_Capacitive_TouchScreen.idc

# Hardware feature permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.audio.output.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.output.xml \
    frameworks/native/data/etc/android.software.app_widgets.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.app_widgets.xml

# Audio configuration
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    device/samsung/lt02wifi/configs/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    frameworks/av/media/libeffects/data/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml

# Media & CODA7542 VPU codecs configuration
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/configs/media/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
    device/samsung/lt02wifi/configs/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    device/samsung/lt02wifi/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    device/samsung/lt02wifi/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_audio.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_telephony.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_telephony.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video_le.xml

# Wi-Fi configuration
PRODUCT_COPY_FILES += \
    external/wpa_supplicant_8/wpa_supplicant/wpa_supplicant_template.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant.conf \
    external/wpa_supplicant_8/wpa_supplicant/wpa_supplicant_template.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant.conf \
    device/samsung/lt02wifi/configs/wifi/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf \
    device/samsung/lt02wifi/configs/wifi/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf

# Include firmware-only vendor tree & common Marvell PXA HALs
$(call inherit-product, vendor/samsung/lt02wifi/lt02wifi-vendor.mk)
$(call inherit-product-if-exists, hardware/marvell/pxa-common/pxa-common.mk)

# Recovery init script (USB configfs/adb): installed into the recovery ramdisk
# root by the init.recovery.pxa988.rc module (rootdir/Android.mk).

# Recovery sets PARAM valid_boot so S-Boot can leave recovery again
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/rootdir/etc/lt02-validboot.sh:$(TARGET_COPY_OUT_RECOVERY)/root/sbin/lt02-validboot.sh

# GPS (SiRF GSD5t): Samsung's HAL from stock firmware behind our wrapper
PRODUCT_PACKAGES += \
    gps.pxa988 \
    libshim_gps \
    android.hardware.media.omx@1.0-service \
    android.hardware.gnss@1.0-impl \
    android.hardware.gnss@1.0-service.lt02

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/gps/lt02-gps.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/lt02-gps.rc \
    frameworks/native/data/etc/android.hardware.location.gps.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.location.gps.xml

# Android 13: first-stage init mounts /system from the fstab in the ramdisk
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/rootdir/etc/fstab.pxa988:$(TARGET_COPY_OUT_RAMDISK)/fstab.pxa988

# Enforce the VINTF manifest: without it every getService() of an undeclared HIDL version waits ~1 s
# ("Potential race detected"); the Bluetooth stack asks for IBluetoothHci 1.1 first and aborts after 500 ms.
PRODUCT_ENFORCE_VINTF_MANIFEST_OVERRIDE := true

# FCM 3 requires a DRM HAL (checked once the VINTF manifest is enforced): software ClearKey
PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey

# Android 13's Bluetooth app enables a profile only if its sysprop is set.
# A2DP/AVRCP: see the Bluetooth audio block below. No HFP.
PRODUCT_VENDOR_PROPERTIES += \
    bluetooth.profile.gatt.enabled=true \
    bluetooth.profile.hid.host.enabled=true \
    bluetooth.profile.hid.device.enabled=true \
    bluetooth.profile.opp.enabled=true \
    bluetooth.profile.pan.panu.enabled=true \
    bluetooth.profile.pan.nap.enabled=true \
    bluetooth.profile.bas.client.enabled=true

# Android 17: mandatory in the framework manifest, no longer pulled in for this product
PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0-service

# The build extracts the kernel's config with the prebuilt xz, which cannot read our ARM-BCJ xz zImage.
# Skip the kernel-config part of the VINTF check (there is no FCM requirement file for 4.19 at level 7 here).
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Android 17 ueventd only reads /system/etc/ueventd.rc and what it imports (/vendor/etc/ueventd.rc);
# /ueventd.pxa988.rc in the root is no longer read, so install the device nodes' permissions there.
PRODUCT_COPY_FILES += \
    device/samsung/lt02wifi/rootdir/etc/ueventd.pxa988.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc

# The HIDL HALs (audio, graphics, sensors, ...) need the service managers, which Android 17
# no longer installs by default.
PRODUCT_HIDL_ENABLED := true
PRODUCT_PACKAGES += \
    hwservicemanager \
    vndservicemanager

# libraries the stock GPS blobs load from the vendor namespace
PRODUCT_PACKAGES += \
    libhardware_legacy.vendor

# libperfmgr (power HAL) needs these two namespaces exported: without them its libraries are
# built but not installed, and system_server hangs at boot waiting for IPower
PRODUCT_SOONG_NAMESPACES += \
    hardware/google/interfaces \
    hardware/google/pixel/power-libperfmgr

# A cold boot on two cores and 1 GB can starve System UI past the stock 20 s service timeout.
PRODUCT_PRODUCT_PROPERTIES += ro.hw_timeout_multiplier=3

# Bluetooth music (A2DP), software encoding: AIDL Bluetooth audio provider
# (loaded by the audio HAL service, brings its own VINTF fragment) and
# audio.bluetooth.default.
PRODUCT_PACKAGES += \
    android.hardware.bluetooth.audio-impl \
    audio.bluetooth.default

PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/config/bluetooth_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_audio_policy_configuration.xml

PRODUCT_VENDOR_PROPERTIES += \
    bluetooth.profile.a2dp.source.enabled=true \
    bluetooth.profile.avrcp.target.enabled=true

$(call inherit-product, device/samsung/lt02wifi/apps/apps.mk)

# Window blur: possible, but off until the user turns it on in Settings (scripts/lt02-blur-build.sh)
PRODUCT_VENDOR_PROPERTIES += ro.surface_flinger.supports_background_blur=1 debug.renderengine.keep_blur_radius=34

# Linux 7.3 test kernel: its modules next to the 4.19 ones, and the video firmware under 7.3's name
PRODUCT_COPY_FILES += \
    $(foreach m,$(wildcard device/samsung/lt02wifi/k73/modules/*.ko),$(m):$(TARGET_COPY_OUT_VENDOR)/lib/modules/k73/$(notdir $(m))) \
    vendor/samsung/lt02wifi/proprietary/vendor/firmware/goya-coda7542-vpu-fw.bin:$(TARGET_COPY_OUT_VENDOR)/firmware/vpu/vpu_fw_coda7542.bin
