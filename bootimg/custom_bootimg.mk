# SPDX-License-Identifier: GPL-3.0-or-later
#
# Custom boot.img / recovery.img packer for Samsung Galaxy Tab 3 Lite 7.0 (goyawifi).
# Packs zImage + DTB + FDT-tail initramfs + /chosen/bootargs for Samsung S-Boot.

LT02_MKBOOTIMG := device/samsung/goyawifi/bootimg/goyawifi-mkbootimg.py
# Android 13 blocks host tools not on its PATH allow-list: use the in-tree dtc tools.
LT02_FDT_TOOLS := $(HOST_OUT_EXECUTABLES)/fdtget $(HOST_OUT_EXECUTABLES)/fdtput
LT02_KERNEL_DTB := $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/arch/$(TARGET_KERNEL_ARCH)/boot/dts/$(TARGET_KERNEL_DTB)
# The DTB is a side product of the kernel rule (make dtbs). A17 ninja needs a declared rule
# (20.0 only worked because a stale DTB was on disk).
$(LT02_KERNEL_DTB): $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/arch/$(TARGET_KERNEL_ARCH)/boot/$(BOARD_KERNEL_IMAGE_NAME)
	$(hide) test -f $@ && touch $@

define build-goyawifi-bootimg
	$(hide) PATH=$(abspath $(HOST_OUT_EXECUTABLES)):$$PATH python3 $(LT02_MKBOOTIMG) \
		--kernel $(1) \
		--dtb $(LT02_KERNEL_DTB) \
		--ramdisk $(2) \
		--cmdline "$(INTERNAL_KERNEL_CMDLINE)$(4)" \
		--base $(BOARD_KERNEL_BASE) \
		--kernel_offset $(BOARD_KERNEL_OFFSET) \
		--ramdisk_offset $(BOARD_RAMDISK_OFFSET) \
		--second_offset $(BOARD_SECOND_OFFSET) \
		--tags_offset $(BOARD_TAGS_OFFSET) \
		--pagesize $(BOARD_KERNEL_PAGESIZE) \
		-o $(3)
endef

$(INSTALLED_BOOTIMAGE_TARGET): $(INSTALLED_KERNEL_TARGET) $(INSTALLED_RAMDISK_TARGET) $(LT02_KERNEL_DTB) $(INTERNAL_BOOTIMAGE_FILES) $(LT02_MKBOOTIMG) $(LT02_FDT_TOOLS) $(MKBOOTIMG)
	$(call pretty,"Target boot image: $@")
	$(call build-goyawifi-bootimg,$(INSTALLED_KERNEL_TARGET),$(INSTALLED_RAMDISK_TARGET),$@)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

.PHONY: bootimage-nodeps
bootimage-nodeps: $(LT02_MKBOOTIMG) $(LT02_FDT_TOOLS)
	@echo "make $@: ignoring dependencies"
	$(call build-goyawifi-bootimg,$(INSTALLED_KERNEL_TARGET),$(INSTALLED_RAMDISK_TARGET),$(INSTALLED_BOOTIMAGE_TARGET))
	$(hide) $(call assert-max-image-size,$(INSTALLED_BOOTIMAGE_TARGET),$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

# Recovery only starts USB/ADB on a debuggable build or an unlocked bootloader. LineageOS
# userdebug is not debuggable and S-Boot reports no state: say "unlocked" in the recovery.
# ADB still needs an authorised key until "Enable ADB" is tapped.
LT02_RECOVERY_CMDLINE := androidboot.verifiedbootstate=orange

LT02_TRIM_RAMDISK := device/samsung/goyawifi/bootimg/lt02-trim-ramdisk.py
$(INSTALLED_RECOVERYIMAGE_TARGET): $(recovery_ramdisk) $(LT02_TRIM_RAMDISK) $(recovery_kernel) $(LT02_KERNEL_DTB) $(RECOVERYIMAGE_EXTRA_DEPS) $(LT02_MKBOOTIMG) $(LT02_FDT_TOOLS)
	@echo "----- Making recovery image ------"
	$(hide) python3 $(LT02_TRIM_RAMDISK) $(recovery_ramdisk) $@.ramdisk
	$(call build-goyawifi-bootimg,$(recovery_kernel),$@.ramdisk,$@, $(LT02_RECOVERY_CMDLINE))
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)

# The kernel rule (re)installs the modules into vendor/lib/modules without declaring them: pack
# /system only after it, or the image can miss the modules (Wi-Fi, Bluetooth).
$(PRODUCT_OUT)/obj/PACKAGING/system_intermediates/system.img: $(PRODUCT_OUT)/obj/KERNEL_OBJ/arch/$(TARGET_KERNEL_ARCH)/boot/$(BOARD_KERNEL_IMAGE_NAME)
