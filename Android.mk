# SPDX-License-Identifier: GPL-3.0-or-later
LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),lt02wifi)
include $(call all-makefiles-under,$(LOCAL_PATH))
include hardware/marvell/pxa-common/Android.mk

# Interruptible boot animation (see TARGET_BOOTANIMATION in BoardConfig.mk).
# Source is vendor/lineage's generated zip at its fixed path.
LT02_BOOTANIM_SRC := $(TARGET_OUT_INTERMEDIATES)/BOOTANIMATION/bootanimation.zip
$(TARGET_BOOTANIMATION): $(LT02_BOOTANIM_SRC)
	@echo "Building lt02wifi bootanimation (interruptible parts)"
	$(hide) rm -rf $(dir $@)work $@ && mkdir -p $(dir $@)work
	$(hide) unzip -q $< -d $(dir $@)work
	$(hide) sed -i -E 's/^c (.*part[1-4])$$/p \1/' $(dir $@)work/desc.txt
	$(hide) cd $(dir $@)work && zip -qr0 $(abspath $@) .

include $(CLEAR_VARS)
LOCAL_MODULE := lt02wifi_no_telephony
LOCAL_MODULE_TAGS := optional
include $(BUILD_PHONY_PACKAGE)
# Wi-Fi only: drop the phone process (com.android.phone) and the SMS/MMS/
# telecom pieces. LOCAL_OVERRIDES_PACKAGES has no effect on phony packages,
# so set it directly (as for lt02wifi_no_se). To keep telecom (in-call/HFP
# glue, runs inside system_server), delete the TelecomShim line.
PACKAGES.lt02wifi_no_telephony.OVERRIDES := \
    TeleService \
    TelephonyProvider \
    MmsService \
    WAPPushManager \
    TelecomShim

include $(CLEAR_VARS)
LOCAL_MODULE := lt02wifi_no_se
LOCAL_MODULE_TAGS := optional
include $(BUILD_PHONY_PACKAGE)
# LOCAL_OVERRIDES_PACKAGES has no effect on phony packages here: set it directly
PACKAGES.lt02wifi_no_se.OVERRIDES := SecureElement
endif
