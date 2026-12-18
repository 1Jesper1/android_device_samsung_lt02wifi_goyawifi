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
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define BLOB "/vendor/lib/hw/gps.sirf.so"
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

/*
 * The blob segfaults (CsrSchedMessagePut) if AGPS set_server arrives before
 * both the GPS and the AGPS interface are initialised, which Android 17 does.
 * Keep the latest server per type and pass it on once both are up.
 */
#define AGPS_TYPES 8
static const void *(*real_get_extension)(const char *);
static const AGpsInterface *real_agps;
static AGpsInterface wrapped_agps;
static int gps_ready, agps_ready;
static struct { int set, port; char host[256]; } server[AGPS_TYPES];

static void flush_servers(void) {
    int type;

    if (!gps_ready || !agps_ready) return;
    for (type = 0; type < AGPS_TYPES; type++) {
        if (!server[type].set) continue;
        server[type].set = 0;
        real_agps->set_server(type, server[type].host, server[type].port);
    }
}

static int wrapper_set_server(AGpsType type, const char *host, int port) {
    if (gps_ready && agps_ready) return real_agps->set_server(type, host, port);
    if (type >= AGPS_TYPES || !host) return -1;
    strlcpy(server[type].host, host, sizeof(server[type].host));
    server[type].port = port;
    server[type].set = 1;
    return 0;
}

static void wrapper_agps_init(AGpsCallbacks *callbacks) {
    real_agps->init(callbacks);
    agps_ready = 1;
    flush_servers();
}

/*
 * The blob also segfaults (CsrSchedMessagePut) in update_network_state when
 * Wi-Fi connects. These calls are only network hints for assisted GPS, so
 * they are not passed on.
 */
static AGpsRilInterface wrapped_ril;

static void wrapper_network_state(int connected, int type, int roaming, const char *extra) {
    (void)connected; (void)type; (void)roaming; (void)extra;
}

static void wrapper_network_availability(int available, const char *apn) {
    (void)available; (void)apn;
}

static const void *wrap_ril(const void *ext) {
    const AGpsRilInterface *real = ext;

    memcpy(&wrapped_ril, ext,
           real->size < sizeof(wrapped_ril) ? real->size : sizeof(wrapped_ril));
    wrapped_ril.update_network_state = wrapper_network_state;
    wrapped_ril.update_network_availability = wrapper_network_availability;
    return &wrapped_ril;
}

static const void *wrapper_get_extension(const char *name) {
    const void *ext = real_get_extension(name);

    if (!ext) return ext;
    if (!strcmp(name, AGPS_RIL_INTERFACE)) return wrap_ril(ext);
    if (strcmp(name, AGPS_INTERFACE)) return ext;
    real_agps = ext;
    memcpy(&wrapped_agps, ext,
           real_agps->size < sizeof(wrapped_agps) ? real_agps->size : sizeof(wrapped_agps));
    wrapped_agps.init = wrapper_agps_init;
    wrapped_agps.set_server = wrapper_set_server;
    return &wrapped_agps;
}

static void (*real_cleanup)(void);

static void wrapper_cleanup(void) {
    gps_ready = agps_ready = 0;
    real_cleanup();
}

/*
 * The Marvell (T110) HAL passes NMEA sentences that are not NUL terminated, which
 * aborts the HIDL service (hidl_string check). Pass on a terminated copy.
 */
static gps_nmea_callback real_nmea_cb;

static void wrapper_nmea(GpsUtcTime timestamp, const char *nmea, int length) {
    char buf[256];

    if (length < 0) return;
    if (length > (int)sizeof(buf) - 1) length = sizeof(buf) - 1;
    memcpy(buf, nmea, length);
    buf[length] = '\0';
    real_nmea_cb(timestamp, buf, length);
}

static gps_sv_status_callback real_sv_cb;

/*
 * The Marvell (T110) HAL reports a longer GpsSvStatus: 32 entries of 24 bytes (one extra word
 * per entry), 788 bytes in all. Repack it into the standard 20-byte layout.
 */
#define MRVL_SV_STATUS_SIZE 788
#define MRVL_SV_ENTRY 24

static void wrapper_sv(GpsSvStatus *st) {
    static int logged;
    const unsigned char *raw = (const unsigned char *)st;
    GpsSvStatus out;
    uint32_t w[6];
    int i, n;

    if (st->size != MRVL_SV_STATUS_SIZE) {
        real_sv_cb(st);
        return;
    }
    memset(&out, 0, sizeof(out));
    out.size = sizeof(out);
    n = st->num_svs;
    if (n < 0) n = 0;
    if (n > GPS_MAX_SVS) n = GPS_MAX_SVS;
    for (i = 0; i < n; i++) {
        memcpy(w, raw + 8 + i * MRVL_SV_ENTRY, sizeof(w));
        if (logged < 4) {
            ALOGI("sv[%d] raw %08x %08x %08x %08x %08x %08x", i, w[0], w[1], w[2], w[3], w[4], w[5]);
            logged++;
        }
        out.sv_list[i].size = sizeof(GpsSvInfo);
        out.sv_list[i].prn = (int)w[1];
        memcpy(&out.sv_list[i].snr, &w[2], 4);
        memcpy(&out.sv_list[i].elevation, &w[3], 4);
        memcpy(&out.sv_list[i].azimuth, &w[4], 4);
    }
    out.num_svs = n;
    memcpy(&out.ephemeris_mask, raw + 8 + GPS_MAX_SVS * MRVL_SV_ENTRY, 12);
    real_sv_cb(&out);
}

static int wrapper_init(GpsCallbacks *callbacks) {
    size_t size = offsetof(GpsCallbacks, set_system_info_cb);

    memcpy(&kitkat_callbacks, callbacks, size);
    kitkat_callbacks.size = size;
    real_nmea_cb = callbacks->nmea_cb;
    if (real_nmea_cb) kitkat_callbacks.nmea_cb = wrapper_nmea;
    real_sv_cb = callbacks->sv_status_cb;
    if (real_sv_cb) kitkat_callbacks.sv_status_cb = wrapper_sv;
    int rc = real_init(&kitkat_callbacks);

    if (rc == 0) {
        gps_ready = 1;
        flush_servers();
    }
    return rc;
}

static const GpsInterface *wrapper_get_interface(struct gps_device_t *device) {
    const GpsInterface *real = real_get_interface(device);

    if (!real) return NULL;
    memcpy(&wrapped, real,
           real->size < sizeof(wrapped) ? real->size : sizeof(wrapped));
    real_init = real->init;
    wrapped.init = wrapper_init;
    real_get_extension = real->get_extension;
    wrapped.get_extension = wrapper_get_extension;
    real_cleanup = real->cleanup;
    wrapped.cleanup = wrapper_cleanup;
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

    /* T110 (Marvell) ships its own shim under another name; T210 uses the common one */
    if (!dlopen("libshim_gps_mrvl.so", RTLD_NOW | RTLD_GLOBAL) &&
        !dlopen(SHIM, RTLD_NOW | RTLD_GLOBAL)) {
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
