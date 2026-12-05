# WebView patched to draw with the ES2-only GPU (the stock one falls back to software).
# Run webview/make-webview.sh before the first build and after a WebView update.
# LT02_STOCK_WEBVIEW=true builds the stock WebView instead.
ifneq ($(LT02_STOCK_WEBVIEW),true)
ifeq ($(wildcard device/samsung/lt02wifi/webview/lt02-webview.apk),)
$(error Patched WebView missing: run device/samsung/lt02wifi/webview/make-webview.sh)
endif
PRODUCT_PACKAGES += lt02_webview
endif
