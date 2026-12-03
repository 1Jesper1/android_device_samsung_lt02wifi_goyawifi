# SPDX-License-Identifier: GPL-3.0-or-later
#
# Bring-up switch for Samsung Galaxy Tab 3 7.0 Wi-Fi (SM-T210 / lt02wifi)
#
# Included by both BoardConfig.mk (kernel command line) and device.mk
# (properties), because product makefiles are evaluated before BoardConfig.mk.
#
# LT02_BRINGUP := true  (default while the port is in bring-up)
#   - SELinux permissive (androidboot.selinux=permissive; only honoured by
#     init on eng/userdebug builds)
#   - unauthenticated ADB (ro.adb.secure=0), ADB enabled on USB by default
#     and re-enabled on every boot of a debuggable build
#
# LT02_BRINGUP := false
#   - SELinux enforcing (the sepolicy is NOT complete yet, expect denials)
#   - ADB authentication as configured by the LineageOS build type
#   - ADB on USB only as the build system and the user's settings decide
#
# To leave bring-up mode, flip this one line (or export LT02_BRINGUP=false).
LT02_BRINGUP ?= true

# Unauthenticated ADB is separate from permissive SELinux: builds handed to
# others must ask on screen before a PC gets a shell.
LT02_ADB_INSECURE ?= false

# Camera: the pxa-common HAL is HAL1, which Android 13 dropped. Off until a
# HAL3 port exists. Read by pxa-common.mk and pxa-common/Android.mk.
PXA_COMMON_HAS_CAMERA ?= true
