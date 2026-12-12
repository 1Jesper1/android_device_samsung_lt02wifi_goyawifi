# Third-party apps shipped with the ROM (updatable by their stores; signatures kept).
PRODUCT_SOONG_NAMESPACES += device/samsung/lt02wifi/apps
PRODUCT_PACKAGES += FDroid NewPipe AuroraStore VLC
# VLC's libraries are compressed in the APK; a system app needs them unpacked next to it.
PRODUCT_COPY_FILES += $(foreach f,$(wildcard device/samsung/lt02wifi/apps/vlc-lib/*.so),\
    $(f):$(TARGET_COPY_OUT_PRODUCT)/app/VLC/lib/arm/$(notdir $(f)))
