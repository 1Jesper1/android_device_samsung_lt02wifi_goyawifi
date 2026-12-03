/* SPDX-License-Identifier: Apache-2.0 */
/* Symbols imported by the KitKat SiRF GPS blob that Android 9 lacks. */
#include <sys/types.h>
#include <unistd.h>

pid_t androidGetTid(void) {
    return gettid();
}

/*
 * OpenSSL's generic control call, used for SUPL (assisted GPS) over TLS.
 * Stubbed: secure assistance does not work; plain positioning is unaffected.
 */
long SSL_ctrl(void *ssl, int cmd, long larg, void *parg) {
    (void)ssl;
    (void)cmd;
    (void)larg;
    (void)parg;
    return 0;
}
