/* SPDX-License-Identifier: Apache-2.0 */
/*
 * gps.pxa988: loads Samsung's KitKat SiRF HAL (gps.sirf.so) on Android 9.
 * The blob has text relocations, which the linker only accepts for an old
 * target SDK level, and imports two symbols that no longer exist (see
 * gps_shim.c). Both are arranged here, without changing the system linker.
 */
#define LOG_TAG "gps_wrapper"

#include <dlfcn.h>
#include <errno.h>
#include <hardware/gps.h>
#include <hardware/hardware.h>
#include <log/log.h>
#include <stddef.h>
#include <string.h>

#define BLOB "/system/lib/hw/gps.sirf.so"
#define SHIM "libshim_gps.so"

/*
 * The KitKat blob's init() fails unless the callback structure is exactly the
 * KitKat one (40 bytes: everything before set_system_info_cb). Android 9
 * passes a longer one, so hand the blob a copy claiming the old size; it then
 * reports satellites through the legacy sv_status_cb.
 */
static const GpsInterface *(*real_get_interface)(struct gps_device_t *);
static int (*real_init)(GpsCallbacks *);
static GpsInterface wrapped;
static GpsCallbacks kitkat_callbacks;

static int wrapper_init(GpsCallbacks *callbacks) {
    size_t size = offsetof(GpsCallbacks, set_system_info_cb);

    memcpy(&kitkat_callbacks, callbacks, size);
    kitkat_callbacks.size = size;
    return real_init(&kitkat_callbacks);
}

/*
 * The blob leaves entries of its AGPS RIL extension empty (or ends the
 * structure early), and Android 9 calls them without checking: the service
 * crashed in update_network_availability. Fill the gaps with no-ops.
 */
static const void *(*real_get_extension)(const char *);
static AGpsRilInterface wrapped_ril;

static void ril_init(AGpsRilCallbacks *c) { (void)c; }
static void ril_ref_location(const AGpsRefLocation *l, size_t n) { (void)l; (void)n; }
static void ril_set_id(AGpsSetIDType t, const char *id) { (void)t; (void)id; }
static void ril_ni_message(uint8_t *m, size_t n) { (void)m; (void)n; }
static void ril_network_state(int c, int t, int r, const char *e) {
    (void)c; (void)t; (void)r; (void)e;
}
static void ril_network_availability(int a, const char *apn) { (void)a; (void)apn; }

#define FILL(member, stub)                                        do {                                                              if (!wrapped_ril.member) {                                        ALOGI("agps_ril: no " #member ", using a stub");              wrapped_ril.member = stub;                                }                                                         } while (0)

static const void *wrapper_get_extension(const char *name) {
    const AGpsRilInterface *ril = real_get_extension(name);

    if (!ril || strcmp(name, AGPS_RIL_INTERFACE)) return ril;
    memset(&wrapped_ril, 0, sizeof(wrapped_ril));
    memcpy(&wrapped_ril, ril,
           ril->size < sizeof(wrapped_ril) ? ril->size : sizeof(wrapped_ril));
    wrapped_ril.size = sizeof(wrapped_ril);
    FILL(init, ril_init);
    FILL(set_ref_location, ril_ref_location);
    FILL(set_set_id, ril_set_id);
    FILL(ni_message, ril_ni_message);
    FILL(update_network_state, ril_network_state);
    FILL(update_network_availability, ril_network_availability);
    return &wrapped_ril;
}

static const GpsInterface *wrapper_get_interface(struct gps_device_t *device) {
    const GpsInterface *real = real_get_interface(device);

    if (!real) return NULL;
    memcpy(&wrapped, real,
           real->size < sizeof(wrapped) ? real->size : sizeof(wrapped));
    real_init = real->init;
    wrapped.init = wrapper_init;
    real_get_extension = real->get_extension;
    if (real_get_extension) wrapped.get_extension = wrapper_get_extension;
    return &wrapped;
}

static int gps_wrapper_open(const hw_module_t *module, const char *name,
                            hw_device_t **device) {
    void (*set_sdk)(int);
    struct hw_module_t *real;
    void *handle;
    struct gps_device_t *gps;
    int rc;

    (void)module;
    set_sdk = (void (*)(int))dlsym(RTLD_DEFAULT,
                                   "android_set_application_target_sdk_version");
    if (set_sdk) set_sdk(22);

    if (!dlopen(SHIM, RTLD_NOW | RTLD_GLOBAL)) {
        ALOGE("%s: %s", SHIM, dlerror());
        return -ENOENT;
    }
    handle = dlopen(BLOB, RTLD_NOW);
    if (!handle) {
        ALOGE("%s: %s", BLOB, dlerror());
        return -ENOENT;
    }
    real = (struct hw_module_t *)dlsym(handle, HAL_MODULE_INFO_SYM_AS_STR);
    if (!real || !real->methods || !real->methods->open) {
        ALOGE("no HAL module in %s", BLOB);
        return -EINVAL;
    }
    ALOGI("loaded %s", BLOB);
    rc = real->methods->open(real, name, device);
    if (rc) return rc;
    gps = (struct gps_device_t *)*device;
    real_get_interface = gps->get_gps_interface;
    gps->get_gps_interface = wrapper_get_interface;
    return 0;
}

static struct hw_module_methods_t gps_wrapper_methods = {
    .open = gps_wrapper_open,
};

struct hw_module_t HAL_MODULE_INFO_SYM = {
    .tag = HARDWARE_MODULE_TAG,
    .version_major = 1,
    .version_minor = 0,
    .id = GPS_HARDWARE_MODULE_ID,
    .name = "SM-T210 SiRF GPS wrapper",
    .author = "lt02",
    .methods = &gps_wrapper_methods,
};
