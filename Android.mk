# SPDX-License-Identifier: GPL-3.0-or-later
LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),lt02wifi)
include $(call all-makefiles-under,$(LOCAL_PATH))
include hardware/marvell/pxa-common/Android.mk

include $(CLEAR_VARS)
LOCAL_MODULE := lt02wifi_no_telephony
LOCAL_MODULE_TAGS := optional
LOCAL_OVERRIDES_PACKAGES := TeleService WAPPushManager
include $(BUILD_PHONY_PACKAGE)
endif
