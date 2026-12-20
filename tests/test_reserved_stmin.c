#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include "isotp.h"
static uint32_t now;
static unsigned calls;
void isotp_user_debug(const char *message, ...) { (void)message; }
uint32_t isotp_user_get_ms(void) { return now; }
int isotp_user_send_can(uint32_t id, const uint8_t *data, uint8_t size) {
    (void)id; (void)data; (void)size; ++calls;
    return ISOTP_RET_OK;
}
static void check(uint8_t stmin, uint8_t expected) {
    uint8_t tx[32], rx[32], payload[20] = {0};
    uint8_t flow[] = {0x30, 0, stmin};
    IsoTpLink link;
    now = 0; calls = 0;
    isotp_init_link(&link, 0x123, tx, sizeof(tx), rx, sizeof(rx));
    assert(isotp_send(&link, payload, sizeof(payload)) == ISOTP_RET_OK);
    isotp_on_can_message(&link, flow, sizeof(flow));
    assert(link.send_st_min == expected);
    now = 1; isotp_poll(&link);
    assert(calls == 2);
    assert(link.send_timer_st == now + expected);
    now = 2; isotp_poll(&link);
    if (expected != 0) {
        assert(calls == 2);
        /* Sample one tick past the deadline. Continuous polling during long
         * gaps also depends on the separate flow-control timeout fix. */
        now += expected;
        isotp_poll(&link);
    }
    assert(calls == 3);
    assert(link.send_status == ISOTP_SEND_STATUS_IDLE);
    assert(link.send_offset == sizeof(payload));
}
int main(void) {
    unsigned value;
    for (value = 0; value <= 0x7F; ++value) check(value, value);
    for (value = 0x80; value <= 0xF0; ++value) check(value, 127);
    for (value = 0xF1; value <= 0xF9; ++value) check(value, 1);
    for (value = 0xFA; value <= 0xFF; ++value) check(value, 127);
    puts("All 256 separation-time encodings passed.");
}
