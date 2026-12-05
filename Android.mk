# SPDX-License-Identifier: GPL-3.0-or-later
LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),goyawifi)
include $(call all-makefiles-under,$(LOCAL_PATH))
include hardware/marvell/pxa-common/Android.mk

# Interruptible boot animation (see TARGET_BOOTANIMATION in BoardConfig.mk).
# Source is vendor/lineage's generated zip at its fixed path.
LT02_BOOTANIM_SRC := $(TARGET_OUT_INTERMEDIATES)/BOOTANIMATION/bootanimation.zip
$(TARGET_BOOTANIMATION): $(LT02_BOOTANIM_SRC)
	@echo "Building goyawifi bootanimation (interruptible parts)"
	$(hide) rm -rf $(dir $@)work $@ && mkdir -p $(dir $@)work
	$(hide) unzip -q $< -d $(dir $@)work
	$(hide) sed -i -E 's/^c (.*part[1-4])$$/p \1/' $(dir $@)work/desc.txt
	$(hide) cd $(dir $@)work && zip -qr0 $(abspath $@) .

include $(CLEAR_VARS)
LOCAL_MODULE := goyawifi_no_telephony
LOCAL_MODULE_TAGS := optional
LOCAL_OVERRIDES_PACKAGES := TeleService WAPPushManager
include $(BUILD_PHONY_PACKAGE)

include $(CLEAR_VARS)
LOCAL_MODULE := goyawifi_no_se
LOCAL_MODULE_TAGS := optional
include $(BUILD_PHONY_PACKAGE)
# LOCAL_OVERRIDES_PACKAGES has no effect on phony packages here: set it directly
PACKAGES.goyawifi_no_se.OVERRIDES := SecureElement
endif
