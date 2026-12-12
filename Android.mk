# SPDX-License-Identifier: GPL-3.0-or-later
LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),goyawifi)
include $(call all-makefiles-under,$(LOCAL_PATH))
include hardware/marvell/pxa-common/Android.mk

include $(CLEAR_VARS)
LOCAL_MODULE := goyawifi_no_telephony
LOCAL_MODULE_TAGS := optional
# Wi-Fi only: drop com.android.phone and the SMS/MMS/telecom pieces (set below; LOCAL_OVERRIDES_PACKAGES is a no-op on phony packages)
include $(BUILD_PHONY_PACKAGE)
PACKAGES.goyawifi_no_telephony.OVERRIDES := TeleService TelephonyProvider MmsService WAPPushManager TelecomShim

include $(CLEAR_VARS)
LOCAL_MODULE := goyawifi_no_se
LOCAL_MODULE_TAGS := optional
include $(BUILD_PHONY_PACKAGE)
# LOCAL_OVERRIDES_PACKAGES has no effect on phony packages here: set it directly
PACKAGES.goyawifi_no_se.OVERRIDES := SecureElement
endif
