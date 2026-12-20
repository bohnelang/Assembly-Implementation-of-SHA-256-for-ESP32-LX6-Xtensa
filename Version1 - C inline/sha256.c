
#include <stdio.h>
#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include <string.h>
#include <inttypes.h>
#include <string.h>

#include "sha256.h"



void sha256_transform3(miner_sha256_hash *ctx, unsigned char *msg);
void sha2563(miner_sha256_hash *ctx, unsigned char *msg, size_t len);
void sha256midstate3(miner_sha256_hash *ctx, hash_block *hb);
bool sha256header3(miner_sha256_hash *midpoint, miner_sha256_hash *ctx, hash_block *hb);

#ifndef BYTESWAP32
#define BYTESWAP32(z) ( __builtin_bswap32(z) )
#endif

#ifndef WORD
#define WORD uint32_t
#endif

static const WORD h0 = 0x6a09e667;
static const WORD h1 = 0xbb67ae85;
static const WORD h2 = 0x3c6ef372;
static const WORD h3 = 0xa54ff53a;
static const WORD h4 = 0x510e527f;
static const WORD h5 = 0x9b05688c;
static const WORD h6 = 0x1f83d9ab;
static const WORD h7 = 0x5be0cd19;


/* 16-word circular message schedule: each W[t] replaces W[t-16]. */

/* --------------------------------------------------
 * SHA-256 compression using a 16-word circular buffer.
 * W[t] overwrites W[t-16] after its old value is consumed.
 * -------------------------------------------------- */



inline static void sha256_store_be32(unsigned char *dst, uint32_t value)
{
    dst[0] = (unsigned char)(value >> 24);
    dst[1] = (unsigned char)(value >> 16);
    dst[2] = (unsigned char)(value >> 8);
    dst[3] = (unsigned char)value;
}



inline static void sha256_compress_ring(uint32_t state[8], const unsigned char block[64])
{
// ESP32 / Xtensa LX6: GCC extended inline assembly
// reg_ptr1 is fixed to a2; reg_ptr2 is fixed to a3.
// a2/a3 are read-write operands because the assembly overwrites them.
register void *reg_ptr1 asm("a2") = (void *)state;
register void *reg_ptr2 asm("a3") = (void *)block;

__asm__ __volatile__ (R"ASM_CODE(
mov.n   a15, a3
mov.n   a13, a2
l32i.n  a2, a13, 0
l32i.n  a3, a13, 4
l32i.n  a4, a13, 8
l32i.n  a5, a13, 12
l32i.n  a6, a13, 16
l32i.n  a7, a13, 20
l32i.n  a8, a13, 24
l32i.n  a9, a13, 28
l32i.n  a12, a15, 0
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f0, a12
movi.n  a13, 0x798
movi.n  a14, 0x145
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x214
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 4
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f1, a12
movi.n  a13, 0x491
movi.n  a14, 0x6e8
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x388
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 8
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f2, a12
movi.n  a13, 0x3cf
movi.n  a14, 0x1f
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x5ae
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 12
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f3, a12
movi.n  a13, 0x3a5
movi.n  a14, 0x6bb
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x74c
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 16
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f4, a12
movi.n  a13, 0x25b
movi.n  a14, 0x2d8
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x1ca
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 20
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f5, a12
movi.n  a13, 0x1f1
movi.n  a14, 0x622
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x2ce
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 24
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f6, a12
movi.n  a13, 0x2a4
movi.n  a14, 0x7f0
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x490
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 28
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f7, a12
movi.n  a13, 0x6d5
movi.n  a14, 0x38b
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x558
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 32
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f8, a12
movi.n  a13, 0x298
movi.n  a14, 0xf5
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x6c0
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 36
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f9, a12
movi.n  a13, 0x301
movi.n  a14, 0x6b
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x94
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 40
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f10, a12
movi.n  a13, 0x5be
movi.n  a14, 0x630
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x120
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 44
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f11, a12
movi.n  a13, 0x5c3
movi.n  a14, 0x18f
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x2a8
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 48
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f12, a12
movi.n  a13, 0x574
movi.n  a14, 0x7cb
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x394
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 52
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f13, a12
movi.n  a13, 0x1fe
movi.n  a14, 0x3d6
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x406
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 56
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f14, a12
movi.n  a13, 0x6a7
movi.n  a14, 0x380
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x4de
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a12, a15, 60
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f15, a12
movi.n  a13, 0x174
movi.n  a14, 0x37e
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x60c
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f0
rfr     a13, f9
add.n   a12, a12, a13
rfr     a13, f1
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f14
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f0, a12
movi.n  a13, 0x1c1
movi.n  a14, 0x36d
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x724
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f1
rfr     a13, f10
add.n   a12, a12, a13
rfr     a13, f2
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f15
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f1, a12
movi.n  a13, 0x786
movi.n  a14, 0x7c8
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x77c
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f2
rfr     a13, f11
add.n   a12, a12, a13
rfr     a13, f3
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f0
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f2, a12
movi.n  a13, 0x5c6
movi.n  a14, 0x33
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x7e
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f3
rfr     a13, f12
add.n   a12, a12, a13
rfr     a13, f4
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f1
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f3, a12
movi.n  a13, 0x1cc
movi.n  a14, 0x194
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x120
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f4
rfr     a13, f13
add.n   a12, a12, a13
rfr     a13, f5
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f2
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f4, a12
movi.n  a13, 0x46f
movi.n  a14, 0x525
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x16e
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f5
rfr     a13, f14
add.n   a12, a12, a13
rfr     a13, f6
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f3
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f5, a12
movi.n  a13, 0x4aa
movi.n  a14, 0x690
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x252
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f6
rfr     a13, f15
add.n   a12, a12, a13
rfr     a13, f7
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f4
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f6, a12
movi.n  a13, 0x1dc
movi.n  a14, 0x615
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x2e4
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f7
rfr     a13, f0
add.n   a12, a12, a13
rfr     a13, f8
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f5
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f7, a12
movi.n  a13, 0xda
movi.n  a14, 0x731
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x3b6
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f8
rfr     a13, f1
add.n   a12, a12, a13
rfr     a13, f9
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f6
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f8, a12
movi.n  a13, 0x152
movi.n  a14, 0x7ca
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x4c0
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f9
rfr     a13, f2
add.n   a12, a12, a13
rfr     a13, f10
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f7
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f9, a12
movi.n  a13, 0x66d
movi.n  a14, 0x638
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x540
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f10
rfr     a13, f3
add.n   a12, a12, a13
rfr     a13, f11
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f8
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f10, a12
movi.n  a13, 0x7c8
movi.n  a14, 0x64
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x580
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f11
rfr     a13, f4
add.n   a12, a12, a13
rfr     a13, f12
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f9
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f11, a12
movi.n  a13, 0x7c7
movi.n  a14, 0x32f
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x5fa
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f12
rfr     a13, f5
add.n   a12, a12, a13
rfr     a13, f13
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f10
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f12, a12
movi.n  a13, 0x3f3
movi.n  a14, 0x401
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x636
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f13
rfr     a13, f6
add.n   a12, a12, a13
rfr     a13, f14
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f11
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f13, a12
movi.n  a13, 0x147
movi.n  a14, 0x4f2
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x6ac
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f14
rfr     a13, f7
add.n   a12, a12, a13
rfr     a13, f15
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f12
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f14, a12
movi.n  a13, 0x351
movi.n  a14, 0x14c
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x36
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f15
rfr     a13, f8
add.n   a12, a12, a13
rfr     a13, f0
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f13
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f15, a12
movi.n  a13, 0x167
movi.n  a14, 0x525
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0xa0
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f0
rfr     a13, f9
add.n   a12, a12, a13
rfr     a13, f1
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f14
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f0, a12
movi.n  a13, 0x285
movi.n  a14, 0x6e1
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x13c
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f1
rfr     a13, f10
add.n   a12, a12, a13
rfr     a13, f2
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f15
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f1, a12
movi.n  a13, 0x138
movi.n  a14, 0x364
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x170
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f2
rfr     a13, f11
add.n   a12, a12, a13
rfr     a13, f3
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f0
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f2, a12
movi.n  a13, 0x5fc
movi.n  a14, 0x58d
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x268
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f3
rfr     a13, f12
add.n   a12, a12, a13
rfr     a13, f4
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f1
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f3, a12
movi.n  a13, 0x513
movi.n  a14, 0x701
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x298
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f4
rfr     a13, f13
add.n   a12, a12, a13
rfr     a13, f5
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f2
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f4, a12
movi.n  a13, 0x354
movi.n  a14, 0x14e
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x328
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f5
rfr     a13, f14
add.n   a12, a12, a13
rfr     a13, f6
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f3
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f5, a12
movi.n  a13, 0x2bb
movi.n  a14, 0x541
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x3b2
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f6
rfr     a13, f15
add.n   a12, a12, a13
rfr     a13, f7
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f4
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f6, a12
movi.n  a13, 0x12e
movi.n  a14, 0x59
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x40e
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f7
rfr     a13, f0
add.n   a12, a12, a13
rfr     a13, f8
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f5
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f7, a12
movi.n  a13, 0x485
movi.n  a14, 0x645
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x492
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f8
rfr     a13, f1
add.n   a12, a12, a13
rfr     a13, f9
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f6
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f8, a12
movi.n  a13, 0xa1
movi.n  a14, 0x7fd
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x514
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f9
rfr     a13, f2
add.n   a12, a12, a13
rfr     a13, f10
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f7
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f9, a12
movi.n  a13, 0x64b
movi.n  a14, 0x34c
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x540
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f10
rfr     a13, f3
add.n   a12, a12, a13
rfr     a13, f11
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f8
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f10, a12
movi.n  a13, 0x370
movi.n  a14, 0x171
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x612
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f11
rfr     a13, f4
add.n   a12, a12, a13
rfr     a13, f12
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f9
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f11, a12
movi.n  a13, 0x1a3
movi.n  a14, 0x58a
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x63a
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f12
rfr     a13, f5
add.n   a12, a12, a13
rfr     a13, f13
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f10
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f12, a12
movi.n  a13, 0x19
movi.n  a14, 0x25d
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x68c
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f13
rfr     a13, f6
add.n   a12, a12, a13
rfr     a13, f14
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f11
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f13, a12
movi.n  a13, 0x624
movi.n  a14, 0x320
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x6b4
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f14
rfr     a13, f7
add.n   a12, a12, a13
rfr     a13, f15
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f12
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f14, a12
movi.n  a13, 0x585
movi.n  a14, 0x1c6
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x7a0
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f15
rfr     a13, f8
add.n   a12, a12, a13
rfr     a13, f0
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f13
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f15, a12
movi.n  a13, 0x70
movi.n  a14, 0x554
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x82
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f0
rfr     a13, f9
add.n   a12, a12, a13
rfr     a13, f1
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f14
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f0, a12
movi.n  a13, 0x116
movi.n  a14, 0x498
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0xcc
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f1
rfr     a13, f10
add.n   a12, a12, a13
rfr     a13, f2
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f15
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f1, a12
movi.n  a13, 0x408
movi.n  a14, 0x6ed
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0xf0
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f2
rfr     a13, f11
add.n   a12, a12, a13
rfr     a13, f3
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f0
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f2, a12
movi.n  a13, 0x74c
movi.n  a14, 0x10e
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x13a
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f3
rfr     a13, f12
add.n   a12, a12, a13
rfr     a13, f4
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f1
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f3, a12
movi.n  a13, 0x4b5
movi.n  a14, 0x617
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x1a4
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f4
rfr     a13, f13
add.n   a12, a12, a13
rfr     a13, f5
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f2
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f4, a12
movi.n  a13, 0x4b3
movi.n  a14, 0x381
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x1c8
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f5
rfr     a13, f14
add.n   a12, a12, a13
rfr     a13, f6
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f3
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f5, a12
movi.n  a13, 0x24a
movi.n  a14, 0x315
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x276
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f6
rfr     a13, f15
add.n   a12, a12, a13
rfr     a13, f7
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f4
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f6, a12
movi.n  a13, 0x24f
movi.n  a14, 0x399
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x2dc
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f7
rfr     a13, f0
add.n   a12, a12, a13
rfr     a13, f8
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f5
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f7, a12
movi.n  a13, 0x7f3
movi.n  a14, 0x5cd
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x340
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f8
rfr     a13, f1
add.n   a12, a12, a13
rfr     a13, f9
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f6
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f8, a12
movi.n  a13, 0x2ee
movi.n  a14, 0x1f0
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x3a4
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f9
rfr     a13, f2
add.n   a12, a12, a13
rfr     a13, f10
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f7
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f9, a12
movi.n  a13, 0x36f
movi.n  a14, 0x4ac
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x3c4
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f10
rfr     a13, f3
add.n   a12, a12, a13
rfr     a13, f11
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f8
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f10, a12
movi.n  a13, 0x14
movi.n  a14, 0x10f
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x426
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f11
rfr     a13, f4
add.n   a12, a12, a13
rfr     a13, f12
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f9
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f11, a12
movi.n  a13, 0x208
movi.n  a14, 0xe0
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x466
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f12
rfr     a13, f5
add.n   a12, a12, a13
rfr     a13, f13
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f10
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f12, a12
movi.n  a13, 0x7fa
movi.n  a14, 0x7df
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x484
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f13
rfr     a13, f6
add.n   a12, a12, a13
rfr     a13, f14
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f11
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f13, a12
movi.n  a13, 0x4eb
movi.n  a14, 0x20d
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x522
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f14
rfr     a13, f7
add.n   a12, a12, a13
rfr     a13, f15
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f12
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f14, a12
movi.n  a13, 0x3f7
movi.n  a14, 0x734
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x5f6
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
rfr     a12, f15
rfr     a13, f8
add.n   a12, a12, a13
rfr     a13, f0
ssai    7
src     a14, a13, a13
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f13
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f15, a12
movi.n  a13, 0xf2
movi.n  a14, 0x62f
slli    a14, a14, 11
or      a13, a13, a14
movi.n  a14, 0x632
slli    a14, a14, 21
or      a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a9
movi.n  a13, -1
xor     a13, a13, a6
and     a13, a13, a8
and     a14, a6, a7
xor     a13, a13, a14
add.n   a12, a12, a13
ssai    6
src     a13, a6, a6
ssai    11
src     a14, a6, a6
xor     a13, a13, a14
ssai    25
src     a14, a6, a6
xor     a13, a13, a14
add.n   a10, a12, a13
and     a12, a3, a4
and     a13, a2, a4
xor     a12, a12, a13
and     a13, a2, a3
xor     a12, a12, a13
ssai    2
src     a13, a2, a2
ssai    13
src     a14, a2, a2
xor     a13, a13, a14
ssai    22
src     a14, a2, a2
xor     a13, a13, a14
add.n   a11, a12, a13
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11
l32i.n  a15, %[state_mem]
l32i.n  a10, a15, 0
add     a10, a10, a2
s32i.n  a10, a15, 0
l32i.n  a10, a15, 4
add     a10, a10, a3
s32i.n  a10, a15, 4
l32i.n  a10, a15, 8
add     a10, a10, a4
s32i.n  a10, a15, 8
l32i.n  a10, a15, 12
add     a10, a10, a5
s32i.n  a10, a15, 12
l32i.n  a10, a15, 16
add     a10, a10, a6
s32i.n  a10, a15, 16
l32i.n  a10, a15, 20
add     a10, a10, a7
s32i.n  a10, a15, 20
l32i.n  a10, a15, 24
add     a10, a10, a8
s32i.n  a10, a15, 24
l32i.n  a10, a15, 28
add     a10, a10, a9
s32i.n  a10, a15, 28
)ASM_CODE"
    : [state_ptr] "+&r" (reg_ptr1),
      [block_ptr] "+&r" (reg_ptr2)
    : [state_mem] "m" (state)
    : "a4", "a5", "a6", "a7", "a8", "a9",
      "a10", "a11", "a12", "a13", "a14", "a15",
      "f0", "f1", "f2", "f3", "f4", "f5", "f6", "f7",
      "f8", "f9", "f10", "f11", "f12", "f13", "f14", "f15",
      "memory");

}

void sha256_transform3(miner_sha256_hash *ctx, unsigned char *msg)
{
        sha256_compress_ring(ctx->hash, msg);
}


void sha2563(miner_sha256_hash *ctx, unsigned char* msg, size_t len) {

    ctx->hash[0] = h0;
    ctx->hash[1] = h1;
    ctx->hash[2] = h2;
    ctx->hash[3] = h3;
    ctx->hash[4] = h4;
    ctx->hash[5] = h5;
    ctx->hash[6] = h6;
    ctx->hash[7] = h7;

    WORD i, j;
    unsigned char m[64] = {0};
    size_t remain = len % 64;
    size_t total_len = len - remain;

    for(i = 0; i < total_len; i+= 64) { sha256_transform3(ctx, &msg[i]); }

    for(i = total_len, j = 0;i < len; ++i, ++j) { m[j] = msg[i]; }
    m[j++] = 0x80;

    if(j > 56) {
       sha256_transform3(ctx, m);
       memset(m, 0, sizeof(m));
    }

    unsigned long long L = len * 8;
    m[63] = L;
    m[62] = L >> 8;
    m[61] = L >> 16;
    m[60] = L >> 24;
    m[59] = L >> 32;
    m[58] = L >> 40;
    m[57] = L >> 48;
    m[56] = L >> 56;

    sha256_transform3(ctx, m);

    ctx->hash[0] = BYTESWAP32(ctx->hash[0]);
    ctx->hash[1] = BYTESWAP32(ctx->hash[1]);
    ctx->hash[2] = BYTESWAP32(ctx->hash[2]);
    ctx->hash[3] = BYTESWAP32(ctx->hash[3]);
    ctx->hash[4] = BYTESWAP32(ctx->hash[4]);
    ctx->hash[5] = BYTESWAP32(ctx->hash[5]);
    ctx->hash[6] = BYTESWAP32(ctx->hash[6]);
    ctx->hash[7] = BYTESWAP32(ctx->hash[7]);

}


void sha256midstate3(miner_sha256_hash *ctx, hash_block *hb)
{
    ctx->hash[0] = h0;
    ctx->hash[1] = h1;
    ctx->hash[2] = h2;
    ctx->hash[3] = h3;
    ctx->hash[4] = h4;
    ctx->hash[5] = h5;
    ctx->hash[6] = h6;
    ctx->hash[7] = h7;

    /* Compress the first 64 bytes of the 80-byte header. */
    sha256_compress_ring(ctx->hash, (const unsigned char *)hb);
}

bool sha256header3(miner_sha256_hash *midpoint,
                  miner_sha256_hash *ctx,
                  hash_block *hb)
{
    unsigned char block[64];
    uint32_t first_hash_state[8];
    uint32_t final_state[8];
    unsigned int i;

    /*
     * First SHA-256: remaining 16 header bytes, padding,
     * and the original 80-byte message length (640 bits).
     */
    memcpy(first_hash_state, midpoint->hash, sizeof(first_hash_state));

    memset(block, 0, sizeof(block));
    memcpy(block, ((const unsigned char *)hb) + 64, 16);
    block[16] = 0x80;
    block[62] = 0x02;
    block[63] = 0x80;

    sha256_compress_ring(first_hash_state, block);

    /*
     * Second SHA-256: the 32-byte first digest, padding,
     * and a 256-bit message length.
     */
    for (i = 0; i < 8; ++i) {
        sha256_store_be32(&block[i * 4U], first_hash_state[i]);
    }

    memset(&block[32], 0, 32);
    block[32] = 0x80;
    block[62] = 0x01;
    block[63] = 0x00;

    final_state[0] = h0;
    final_state[1] = h1;
    final_state[2] = h2;
    final_state[3] = h3;
    final_state[4] = h4;
    final_state[5] = h5;
    final_state[6] = h6;
    final_state[7] = h7;

    sha256_compress_ring(final_state, block);

    /* Preserve BitsyMiner's 16-bit early-rejection condition. */
    if (final_state[7] & 0xffffU) {
        return false;
    }

    for (i = 0; i < 8; ++i) {
        ctx->hash[i] = BYTESWAP32(final_state[i]);
    }

    return true;
}
