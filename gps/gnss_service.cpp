/* SPDX-License-Identifier: Apache-2.0 */
/*
 * AOSP's gnss@1.0 service, but on /dev/binder instead of /dev/vndbinder.
 * Android 13's libhardware_legacy takes wake locks through the system
 * suspend service, which only exists on /dev/binder. On /dev/vndbinder the
 * SiRF blob's first wake lock (taken in a thread that init() waits for)
 * never returns, so setCallback hung and system_server's watchdog fired.
 */
#define LOG_TAG "android.hardware.gnss@1.0-service.lt02"

#include <android/hardware/gnss/1.0/IGnss.h>
#include <binder/ProcessState.h>
#include <hidl/LegacySupport.h>
#include <stdlib.h>

using android::hardware::defaultPassthroughServiceImplementation;
using android::hardware::gnss::V1_0::IGnss;

int main() {
    // The shim is loaded by now; shells started by the blob cannot link with it preloaded.
    unsetenv("LD_PRELOAD");
    android::ProcessState::initWithDriver("/dev/binder");
    return defaultPassthroughServiceImplementation<IGnss>();
}
