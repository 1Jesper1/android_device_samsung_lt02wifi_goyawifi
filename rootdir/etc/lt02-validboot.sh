#!/system/bin/sh
# S-Boot boots RECOVERY for as long as the u32 "valid_boot" at PARAM + 0x7F0010
# is 0. Samsung's recovery sets it to 1; do the same so a reboot leaves recovery.
P=/dev/block/mmcblk0p7
# Only write if p7 has the size of PARAM (8 MiB = 16384 sectors).
[ "$(cat /sys/class/block/mmcblk0p7/size)" = 16384 ] || exit 1
printf '\001\000\000\000' | dd of=$P bs=1 seek=8323088 conv=notrunc
sync
