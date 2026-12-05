# SPDX-License-Identifier: GPL-3.0-or-later
#
# LineageOS 20.0 product definition for Samsung Galaxy Tab 3 7.0 Wi-Fi (SM-T210 / lt02wifi)

# Kernel 4.19 cannot run the userfaultfd GC. Without this the build compiles apps
# for it and ART rejects every preopted odex ("Read barrier state mismatch").
# Must be set in this file: from device.mk it loses to default_art_config.mk.
PRODUCT_ENABLE_UFFD_GC := false

# No equalizer app (RAM)
TARGET_EXCLUDES_AUDIOFX := true

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, device/samsung/lt02wifi/device.mk)
$(call inherit-product, device/samsung/lt02wifi/webview/webview.mk)
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

# Wi-Fi only tablet: exclude persistent/unused telephony services (~23 MiB RAM saved)
PRODUCT_PACKAGES += lt02wifi_no_telephony

# No secure element hardware
PRODUCT_PACKAGES += lt02wifi_no_se

PRODUCT_NAME := lineage_lt02wifi
PRODUCT_DEVICE := lt02wifi
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
PRODUCT_MODEL := SM-T210

PRODUCT_CHARACTERISTICS := tablet

PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceProduct=lt02wifi \
    DeviceName=lt02wifi
