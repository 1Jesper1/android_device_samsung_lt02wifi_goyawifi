# SPDX-License-Identifier: GPL-3.0-or-later
#
# LineageOS 16.0 product definition for Samsung Galaxy Tab 3 7.0 Wi-Fi (SM-T210 / lt02wifi)

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, device/samsung/lt02wifi/device.mk)
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)

# Wi-Fi only tablet: exclude persistent/unused telephony services (~23 MiB RAM saved)
PRODUCT_PACKAGES += lt02wifi_no_telephony

PRODUCT_NAME := lineage_lt02wifi
PRODUCT_DEVICE := lt02wifi
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
PRODUCT_MODEL := SM-T210

PRODUCT_CHARACTERISTICS := tablet

BUILD_FINGERPRINT := samsung/lt02wifi/lt02wifi:9/PQ3A.190801.002/1:userdebug/test-keys

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_NAME=lt02wifi \
    TARGET_DEVICE=lt02wifi \
    PRIVATE_BUILD_DESC="lt02wifi-userdebug 9 PQ3A.190801.002 1 test-keys" \
    BUILD_FINGERPRINT=$(BUILD_FINGERPRINT)
