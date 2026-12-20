.section .text

.set XT_STK_A2,             16
.set XT_STK_A3,             20
.set XT_STK_A4,             24
.set XT_STK_A5,             28
.set XT_STK_A6,             32
.set XT_STK_A7,             36
.set XT_STK_A8,             40
.set XT_STK_A9,             44

.global   sha256_esp32_lx6_asm_sw
.type     sha256_esp32_lx6_asm_sw,@function

.align 4


sha256_esp32_lx6_asm_sw:

entry   a1, 160


# Save all 8 register A2 - A9 to stack ...
s32i.n  a2,  a1, +XT_STK_A2
s32i.n  a3,  a1, +XT_STK_A3
s32i.n  a4,  a1, +XT_STK_A4
s32i.n  a5,  a1, +XT_STK_A5
s32i.n  a6,  a1, +XT_STK_A6
s32i.n  a7,  a1, +XT_STK_A7
s32i.n  a8,  a1, +XT_STK_A8
s32i.n  a9,  a1, +XT_STK_A9

# First 16 round a15 stores pointer
mov.n   a15, a3

# Initial load of a - h with state[0] - state[7] into regiter a2 - a9
# a = state[0]; b = state[1]; c = state[2]; d = state[3]; e = state[4]; f = state[5]; g = state[6]; h = state[7];
mov.n   a13, a2
l32i.n  a2, a13, 0
l32i.n  a3, a13, 4
l32i.n  a4, a13, 8
l32i.n  a5, a13, 12
l32i.n  a6, a13, 16
l32i.n  a7, a13, 20
l32i.n  a8, a13, 24
l32i.n  a9, a13, 28


# +-+-+-+ Round 0 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x428a2f98 + w[0];
# with w[0] = ((uint32_t)block[0] << 24) | ((uint32_t)block[0 + 1U] << 16) | ((uint32_t)block[0 + 2U] << 8) | (uint32_t)block[0 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 0
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f0, a12
#rfr    a12, f0
# 0x428a2f98 = ( (0x214<<21) | (0x145<<11) | (0x798) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 1 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x71374491 + w[1];
# with w[1] = ((uint32_t)block[4] << 24) | ((uint32_t)block[4 + 1U] << 16) | ((uint32_t)block[4 + 2U] << 8) | (uint32_t)block[4 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 4
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f1, a12
#rfr    a12, f1
# 0x71374491 = ( (0x388<<21) | (0x6e8<<11) | (0x491) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 2 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xb5c0fbcf + w[2];
# with w[2] = ((uint32_t)block[8] << 24) | ((uint32_t)block[8 + 1U] << 16) | ((uint32_t)block[8 + 2U] << 8) | (uint32_t)block[8 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 8
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f2, a12
#rfr    a12, f2
# 0xb5c0fbcf = ( (0x5ae<<21) | (0x1f<<11) | (0x3cf) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 3 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xe9b5dba5 + w[3];
# with w[3] = ((uint32_t)block[12] << 24) | ((uint32_t)block[12 + 1U] << 16) | ((uint32_t)block[12 + 2U] << 8) | (uint32_t)block[12 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 12
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f3, a12
#rfr    a12, f3
# 0xe9b5dba5 = ( (0x74c<<21) | (0x6bb<<11) | (0x3a5) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 4 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x3956c25b + w[4];
# with w[4] = ((uint32_t)block[16] << 24) | ((uint32_t)block[16 + 1U] << 16) | ((uint32_t)block[16 + 2U] << 8) | (uint32_t)block[16 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 16
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f4, a12
#rfr    a12, f4
# 0x3956c25b = ( (0x1ca<<21) | (0x2d8<<11) | (0x25b) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 5 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x59f111f1 + w[5];
# with w[5] = ((uint32_t)block[20] << 24) | ((uint32_t)block[20 + 1U] << 16) | ((uint32_t)block[20 + 2U] << 8) | (uint32_t)block[20 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 20
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f5, a12
#rfr    a12, f5
# 0x59f111f1 = ( (0x2ce<<21) | (0x622<<11) | (0x1f1) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 6 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x923f82a4 + w[6];
# with w[6] = ((uint32_t)block[24] << 24) | ((uint32_t)block[24 + 1U] << 16) | ((uint32_t)block[24 + 2U] << 8) | (uint32_t)block[24 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 24
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f6, a12
#rfr    a12, f6
# 0x923f82a4 = ( (0x490<<21) | (0x7f0<<11) | (0x2a4) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 7 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xab1c5ed5 + w[7];
# with w[7] = ((uint32_t)block[28] << 24) | ((uint32_t)block[28 + 1U] << 16) | ((uint32_t)block[28 + 2U] << 8) | (uint32_t)block[28 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 28
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f7, a12
#rfr    a12, f7
# 0xab1c5ed5 = ( (0x558<<21) | (0x38b<<11) | (0x6d5) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 8 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xd807aa98 + w[8];
# with w[8] = ((uint32_t)block[32] << 24) | ((uint32_t)block[32 + 1U] << 16) | ((uint32_t)block[32 + 2U] << 8) | (uint32_t)block[32 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 32
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f8, a12
#rfr    a12, f8
# 0xd807aa98 = ( (0x6c0<<21) | (0xf5<<11) | (0x298) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 9 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x12835b01 + w[9];
# with w[9] = ((uint32_t)block[36] << 24) | ((uint32_t)block[36 + 1U] << 16) | ((uint32_t)block[36 + 2U] << 8) | (uint32_t)block[36 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 36
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f9, a12
#rfr    a12, f9
# 0x12835b01 = ( (0x94<<21) | (0x6b<<11) | (0x301) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 10 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x243185be + w[10];
# with w[10] = ((uint32_t)block[40] << 24) | ((uint32_t)block[40 + 1U] << 16) | ((uint32_t)block[40 + 2U] << 8) | (uint32_t)block[40 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 40
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f10, a12
#rfr    a12, f10
# 0x243185be = ( (0x120<<21) | (0x630<<11) | (0x5be) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 11 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x550c7dc3 + w[11];
# with w[11] = ((uint32_t)block[44] << 24) | ((uint32_t)block[44 + 1U] << 16) | ((uint32_t)block[44 + 2U] << 8) | (uint32_t)block[44 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 44
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f11, a12
#rfr    a12, f11
# 0x550c7dc3 = ( (0x2a8<<21) | (0x18f<<11) | (0x5c3) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 12 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x72be5d74 + w[12];
# with w[12] = ((uint32_t)block[48] << 24) | ((uint32_t)block[48 + 1U] << 16) | ((uint32_t)block[48 + 2U] << 8) | (uint32_t)block[48 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 48
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f12, a12
#rfr    a12, f12
# 0x72be5d74 = ( (0x394<<21) | (0x7cb<<11) | (0x574) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 13 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x80deb1fe + w[13];
# with w[13] = ((uint32_t)block[52] << 24) | ((uint32_t)block[52 + 1U] << 16) | ((uint32_t)block[52 + 2U] << 8) | (uint32_t)block[52 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 52
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f13, a12
#rfr    a12, f13
# 0x80deb1fe = ( (0x406<<21) | (0x3d6<<11) | (0x1fe) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 14 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x9bdc06a7 + w[14];
# with w[14] = ((uint32_t)block[56] << 24) | ((uint32_t)block[56 + 1U] << 16) | ((uint32_t)block[56 + 2U] << 8) | (uint32_t)block[56 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 56
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f14, a12
#rfr    a12, f14
# 0x9bdc06a7 = ( (0x4de<<21) | (0x380<<11) | (0x6a7) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 15 +-+-+-+
# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xc19bf174 + w[15];
# with w[15] = ((uint32_t)block[60] << 24) | ((uint32_t)block[60 + 1U] << 16) | ((uint32_t)block[60 + 2U] << 8) | (uint32_t)block[60 + 3U];
# Byteswap32 a12 -> 0x11223344  Output: a12 = 0x44332211
l32i.n  a12, a15, 60
ssai    8
srli    a13, a12, 16
src     a13, a13, a12
src     a13, a13, a13
src     a12, a12, a13
wfr     f15, a12
#rfr    a12, f15
# 0xc19bf174 = ( (0x60c<<21) | (0x37e<<11) | (0x174) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 16 +-+-+-+
# R1(0) (w[0] = w[0] + w[9] + (rotr32(w[1],7) ^ (rotr32(w[1],18) ^ (w[1] >> 3))) + (rotr32(w[14],17) ^ rotr32(w[14],19) ^ (w[14] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xe49b69c1 + w[0];
#rfr     a12, f0
# 0xe49b69c1 = ( (0x724<<21) | (0x36d<<11) | (0x1c1) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 17 +-+-+-+
# R1(1) (w[1] = w[1] + w[10] + (rotr32(w[2],7) ^ (rotr32(w[2],18) ^ (w[2] >> 3))) + (rotr32(w[15],17) ^ rotr32(w[15],19) ^ (w[15] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xefbe4786 + w[1];
#rfr     a12, f1
# 0xefbe4786 = ( (0x77c<<21) | (0x7c8<<11) | (0x786) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 18 +-+-+-+
# R1(2) (w[2] = w[2] + w[11] + (rotr32(w[3],7) ^ (rotr32(w[3],18) ^ (w[3] >> 3))) + (rotr32(w[0],17) ^ rotr32(w[0],19) ^ (w[0] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x0fc19dc6 + w[2];
#rfr     a12, f2
# 0x0fc19dc6 = ( (0x7e<<21) | (0x33<<11) | (0x5c6) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 19 +-+-+-+
# R1(3) (w[3] = w[3] + w[12] + (rotr32(w[4],7) ^ (rotr32(w[4],18) ^ (w[4] >> 3))) + (rotr32(w[1],17) ^ rotr32(w[1],19) ^ (w[1] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x240ca1cc + w[3];
#rfr     a12, f3
# 0x240ca1cc = ( (0x120<<21) | (0x194<<11) | (0x1cc) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 20 +-+-+-+
# R1(4) (w[4] = w[4] + w[13] + (rotr32(w[5],7) ^ (rotr32(w[5],18) ^ (w[5] >> 3))) + (rotr32(w[2],17) ^ rotr32(w[2],19) ^ (w[2] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x2de92c6f + w[4];
#rfr     a12, f4
# 0x2de92c6f = ( (0x16e<<21) | (0x525<<11) | (0x46f) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 21 +-+-+-+
# R1(5) (w[5] = w[5] + w[14] + (rotr32(w[6],7) ^ (rotr32(w[6],18) ^ (w[6] >> 3))) + (rotr32(w[3],17) ^ rotr32(w[3],19) ^ (w[3] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x4a7484aa + w[5];
#rfr     a12, f5
# 0x4a7484aa = ( (0x252<<21) | (0x690<<11) | (0x4aa) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 22 +-+-+-+
# R1(6) (w[6] = w[6] + w[15] + (rotr32(w[7],7) ^ (rotr32(w[7],18) ^ (w[7] >> 3))) + (rotr32(w[4],17) ^ rotr32(w[4],19) ^ (w[4] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x5cb0a9dc + w[6];
#rfr     a12, f6
# 0x5cb0a9dc = ( (0x2e4<<21) | (0x615<<11) | (0x1dc) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 23 +-+-+-+
# R1(7) (w[7] = w[7] + w[0] + (rotr32(w[8],7) ^ (rotr32(w[8],18) ^ (w[8] >> 3))) + (rotr32(w[5],17) ^ rotr32(w[5],19) ^ (w[5] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x76f988da + w[7];
#rfr     a12, f7
# 0x76f988da = ( (0x3b6<<21) | (0x731<<11) | (0xda) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 24 +-+-+-+
# R1(8) (w[8] = w[8] + w[1] + (rotr32(w[9],7) ^ (rotr32(w[9],18) ^ (w[9] >> 3))) + (rotr32(w[6],17) ^ rotr32(w[6],19) ^ (w[6] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x983e5152 + w[8];
#rfr     a12, f8
# 0x983e5152 = ( (0x4c0<<21) | (0x7ca<<11) | (0x152) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 25 +-+-+-+
# R1(9) (w[9] = w[9] + w[2] + (rotr32(w[10],7) ^ (rotr32(w[10],18) ^ (w[10] >> 3))) + (rotr32(w[7],17) ^ rotr32(w[7],19) ^ (w[7] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xa831c66d + w[9];
#rfr     a12, f9
# 0xa831c66d = ( (0x540<<21) | (0x638<<11) | (0x66d) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 26 +-+-+-+
# R1(10) (w[10] = w[10] + w[3] + (rotr32(w[11],7) ^ (rotr32(w[11],18) ^ (w[11] >> 3))) + (rotr32(w[8],17) ^ rotr32(w[8],19) ^ (w[8] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xb00327c8 + w[10];
#rfr     a12, f10
# 0xb00327c8 = ( (0x580<<21) | (0x64<<11) | (0x7c8) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 27 +-+-+-+
# R1(11) (w[11] = w[11] + w[4] + (rotr32(w[12],7) ^ (rotr32(w[12],18) ^ (w[12] >> 3))) + (rotr32(w[9],17) ^ rotr32(w[9],19) ^ (w[9] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xbf597fc7 + w[11];
#rfr     a12, f11
# 0xbf597fc7 = ( (0x5fa<<21) | (0x32f<<11) | (0x7c7) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 28 +-+-+-+
# R1(12) (w[12] = w[12] + w[5] + (rotr32(w[13],7) ^ (rotr32(w[13],18) ^ (w[13] >> 3))) + (rotr32(w[10],17) ^ rotr32(w[10],19) ^ (w[10] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xc6e00bf3 + w[12];
#rfr     a12, f12
# 0xc6e00bf3 = ( (0x636<<21) | (0x401<<11) | (0x3f3) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 29 +-+-+-+
# R1(13) (w[13] = w[13] + w[6] + (rotr32(w[14],7) ^ (rotr32(w[14],18) ^ (w[14] >> 3))) + (rotr32(w[11],17) ^ rotr32(w[11],19) ^ (w[11] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xd5a79147 + w[13];
#rfr     a12, f13
# 0xd5a79147 = ( (0x6ac<<21) | (0x4f2<<11) | (0x147) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 30 +-+-+-+
# R1(14) (w[14] = w[14] + w[7] + (rotr32(w[15],7) ^ (rotr32(w[15],18) ^ (w[15] >> 3))) + (rotr32(w[12],17) ^ rotr32(w[12],19) ^ (w[12] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x06ca6351 + w[14];
#rfr     a12, f14
# 0x06ca6351 = ( (0x36<<21) | (0x14c<<11) | (0x351) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 31 +-+-+-+
# R1(15) (w[15] = w[15] + w[8] + (rotr32(w[0],7) ^ (rotr32(w[0],18) ^ (w[0] >> 3))) + (rotr32(w[13],17) ^ rotr32(w[13],19) ^ (w[13] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x14292967 + w[15];
#rfr     a12, f15
# 0x14292967 = ( (0xa0<<21) | (0x525<<11) | (0x167) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 32 +-+-+-+
# R1(0) (w[0] = w[0] + w[9] + (rotr32(w[1],7) ^ (rotr32(w[1],18) ^ (w[1] >> 3))) + (rotr32(w[14],17) ^ rotr32(w[14],19) ^ (w[14] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x27b70a85 + w[0];
#rfr     a12, f0
# 0x27b70a85 = ( (0x13c<<21) | (0x6e1<<11) | (0x285) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 33 +-+-+-+
# R1(1) (w[1] = w[1] + w[10] + (rotr32(w[2],7) ^ (rotr32(w[2],18) ^ (w[2] >> 3))) + (rotr32(w[15],17) ^ rotr32(w[15],19) ^ (w[15] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x2e1b2138 + w[1];
#rfr     a12, f1
# 0x2e1b2138 = ( (0x170<<21) | (0x364<<11) | (0x138) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 34 +-+-+-+
# R1(2) (w[2] = w[2] + w[11] + (rotr32(w[3],7) ^ (rotr32(w[3],18) ^ (w[3] >> 3))) + (rotr32(w[0],17) ^ rotr32(w[0],19) ^ (w[0] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x4d2c6dfc + w[2];
#rfr     a12, f2
# 0x4d2c6dfc = ( (0x268<<21) | (0x58d<<11) | (0x5fc) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 35 +-+-+-+
# R1(3) (w[3] = w[3] + w[12] + (rotr32(w[4],7) ^ (rotr32(w[4],18) ^ (w[4] >> 3))) + (rotr32(w[1],17) ^ rotr32(w[1],19) ^ (w[1] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x53380d13 + w[3];
#rfr     a12, f3
# 0x53380d13 = ( (0x298<<21) | (0x701<<11) | (0x513) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 36 +-+-+-+
# R1(4) (w[4] = w[4] + w[13] + (rotr32(w[5],7) ^ (rotr32(w[5],18) ^ (w[5] >> 3))) + (rotr32(w[2],17) ^ rotr32(w[2],19) ^ (w[2] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x650a7354 + w[4];
#rfr     a12, f4
# 0x650a7354 = ( (0x328<<21) | (0x14e<<11) | (0x354) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 37 +-+-+-+
# R1(5) (w[5] = w[5] + w[14] + (rotr32(w[6],7) ^ (rotr32(w[6],18) ^ (w[6] >> 3))) + (rotr32(w[3],17) ^ rotr32(w[3],19) ^ (w[3] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x766a0abb + w[5];
#rfr     a12, f5
# 0x766a0abb = ( (0x3b2<<21) | (0x541<<11) | (0x2bb) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 38 +-+-+-+
# R1(6) (w[6] = w[6] + w[15] + (rotr32(w[7],7) ^ (rotr32(w[7],18) ^ (w[7] >> 3))) + (rotr32(w[4],17) ^ rotr32(w[4],19) ^ (w[4] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x81c2c92e + w[6];
#rfr     a12, f6
# 0x81c2c92e = ( (0x40e<<21) | (0x59<<11) | (0x12e) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 39 +-+-+-+
# R1(7) (w[7] = w[7] + w[0] + (rotr32(w[8],7) ^ (rotr32(w[8],18) ^ (w[8] >> 3))) + (rotr32(w[5],17) ^ rotr32(w[5],19) ^ (w[5] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x92722c85 + w[7];
#rfr     a12, f7
# 0x92722c85 = ( (0x492<<21) | (0x645<<11) | (0x485) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 40 +-+-+-+
# R1(8) (w[8] = w[8] + w[1] + (rotr32(w[9],7) ^ (rotr32(w[9],18) ^ (w[9] >> 3))) + (rotr32(w[6],17) ^ rotr32(w[6],19) ^ (w[6] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xa2bfe8a1 + w[8];
#rfr     a12, f8
# 0xa2bfe8a1 = ( (0x514<<21) | (0x7fd<<11) | (0xa1) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 41 +-+-+-+
# R1(9) (w[9] = w[9] + w[2] + (rotr32(w[10],7) ^ (rotr32(w[10],18) ^ (w[10] >> 3))) + (rotr32(w[7],17) ^ rotr32(w[7],19) ^ (w[7] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xa81a664b + w[9];
#rfr     a12, f9
# 0xa81a664b = ( (0x540<<21) | (0x34c<<11) | (0x64b) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 42 +-+-+-+
# R1(10) (w[10] = w[10] + w[3] + (rotr32(w[11],7) ^ (rotr32(w[11],18) ^ (w[11] >> 3))) + (rotr32(w[8],17) ^ rotr32(w[8],19) ^ (w[8] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xc24b8b70 + w[10];
#rfr     a12, f10
# 0xc24b8b70 = ( (0x612<<21) | (0x171<<11) | (0x370) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 43 +-+-+-+
# R1(11) (w[11] = w[11] + w[4] + (rotr32(w[12],7) ^ (rotr32(w[12],18) ^ (w[12] >> 3))) + (rotr32(w[9],17) ^ rotr32(w[9],19) ^ (w[9] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xc76c51a3 + w[11];
#rfr     a12, f11
# 0xc76c51a3 = ( (0x63a<<21) | (0x58a<<11) | (0x1a3) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 44 +-+-+-+
# R1(12) (w[12] = w[12] + w[5] + (rotr32(w[13],7) ^ (rotr32(w[13],18) ^ (w[13] >> 3))) + (rotr32(w[10],17) ^ rotr32(w[10],19) ^ (w[10] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xd192e819 + w[12];
#rfr     a12, f12
# 0xd192e819 = ( (0x68c<<21) | (0x25d<<11) | (0x19) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 45 +-+-+-+
# R1(13) (w[13] = w[13] + w[6] + (rotr32(w[14],7) ^ (rotr32(w[14],18) ^ (w[14] >> 3))) + (rotr32(w[11],17) ^ rotr32(w[11],19) ^ (w[11] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xd6990624 + w[13];
#rfr     a12, f13
# 0xd6990624 = ( (0x6b4<<21) | (0x320<<11) | (0x624) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 46 +-+-+-+
# R1(14) (w[14] = w[14] + w[7] + (rotr32(w[15],7) ^ (rotr32(w[15],18) ^ (w[15] >> 3))) + (rotr32(w[12],17) ^ rotr32(w[12],19) ^ (w[12] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xf40e3585 + w[14];
#rfr     a12, f14
# 0xf40e3585 = ( (0x7a0<<21) | (0x1c6<<11) | (0x585) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 47 +-+-+-+
# R1(15) (w[15] = w[15] + w[8] + (rotr32(w[0],7) ^ (rotr32(w[0],18) ^ (w[0] >> 3))) + (rotr32(w[13],17) ^ rotr32(w[13],19) ^ (w[13] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x106aa070 + w[15];
#rfr     a12, f15
# 0x106aa070 = ( (0x82<<21) | (0x554<<11) | (0x70) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 48 +-+-+-+
# R1(0) (w[0] = w[0] + w[9] + (rotr32(w[1],7) ^ (rotr32(w[1],18) ^ (w[1] >> 3))) + (rotr32(w[14],17) ^ rotr32(w[14],19) ^ (w[14] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x19a4c116 + w[0];
#rfr     a12, f0
# 0x19a4c116 = ( (0xcc<<21) | (0x498<<11) | (0x116) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 49 +-+-+-+
# R1(1) (w[1] = w[1] + w[10] + (rotr32(w[2],7) ^ (rotr32(w[2],18) ^ (w[2] >> 3))) + (rotr32(w[15],17) ^ rotr32(w[15],19) ^ (w[15] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x1e376c08 + w[1];
#rfr     a12, f1
# 0x1e376c08 = ( (0xf0<<21) | (0x6ed<<11) | (0x408) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 50 +-+-+-+
# R1(2) (w[2] = w[2] + w[11] + (rotr32(w[3],7) ^ (rotr32(w[3],18) ^ (w[3] >> 3))) + (rotr32(w[0],17) ^ rotr32(w[0],19) ^ (w[0] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x2748774c + w[2];
#rfr     a12, f2
# 0x2748774c = ( (0x13a<<21) | (0x10e<<11) | (0x74c) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 51 +-+-+-+
# R1(3) (w[3] = w[3] + w[12] + (rotr32(w[4],7) ^ (rotr32(w[4],18) ^ (w[4] >> 3))) + (rotr32(w[1],17) ^ rotr32(w[1],19) ^ (w[1] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x34b0bcb5 + w[3];
#rfr     a12, f3
# 0x34b0bcb5 = ( (0x1a4<<21) | (0x617<<11) | (0x4b5) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 52 +-+-+-+
# R1(4) (w[4] = w[4] + w[13] + (rotr32(w[5],7) ^ (rotr32(w[5],18) ^ (w[5] >> 3))) + (rotr32(w[2],17) ^ rotr32(w[2],19) ^ (w[2] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x391c0cb3 + w[4];
#rfr     a12, f4
# 0x391c0cb3 = ( (0x1c8<<21) | (0x381<<11) | (0x4b3) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 53 +-+-+-+
# R1(5) (w[5] = w[5] + w[14] + (rotr32(w[6],7) ^ (rotr32(w[6],18) ^ (w[6] >> 3))) + (rotr32(w[3],17) ^ rotr32(w[3],19) ^ (w[3] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x4ed8aa4a + w[5];
#rfr     a12, f5
# 0x4ed8aa4a = ( (0x276<<21) | (0x315<<11) | (0x24a) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 54 +-+-+-+
# R1(6) (w[6] = w[6] + w[15] + (rotr32(w[7],7) ^ (rotr32(w[7],18) ^ (w[7] >> 3))) + (rotr32(w[4],17) ^ rotr32(w[4],19) ^ (w[4] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x5b9cca4f + w[6];
#rfr     a12, f6
# 0x5b9cca4f = ( (0x2dc<<21) | (0x399<<11) | (0x24f) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 55 +-+-+-+
# R1(7) (w[7] = w[7] + w[0] + (rotr32(w[8],7) ^ (rotr32(w[8],18) ^ (w[8] >> 3))) + (rotr32(w[5],17) ^ rotr32(w[5],19) ^ (w[5] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x682e6ff3 + w[7];
#rfr     a12, f7
# 0x682e6ff3 = ( (0x340<<21) | (0x5cd<<11) | (0x7f3) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 56 +-+-+-+
# R1(8) (w[8] = w[8] + w[1] + (rotr32(w[9],7) ^ (rotr32(w[9],18) ^ (w[9] >> 3))) + (rotr32(w[6],17) ^ rotr32(w[6],19) ^ (w[6] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x748f82ee + w[8];
#rfr     a12, f8
# 0x748f82ee = ( (0x3a4<<21) | (0x1f0<<11) | (0x2ee) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 57 +-+-+-+
# R1(9) (w[9] = w[9] + w[2] + (rotr32(w[10],7) ^ (rotr32(w[10],18) ^ (w[10] >> 3))) + (rotr32(w[7],17) ^ rotr32(w[7],19) ^ (w[7] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x78a5636f + w[9];
#rfr     a12, f9
# 0x78a5636f = ( (0x3c4<<21) | (0x4ac<<11) | (0x36f) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 58 +-+-+-+
# R1(10) (w[10] = w[10] + w[3] + (rotr32(w[11],7) ^ (rotr32(w[11],18) ^ (w[11] >> 3))) + (rotr32(w[8],17) ^ rotr32(w[8],19) ^ (w[8] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x84c87814 + w[10];
#rfr     a12, f10
# 0x84c87814 = ( (0x426<<21) | (0x10f<<11) | (0x14) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 59 +-+-+-+
# R1(11) (w[11] = w[11] + w[4] + (rotr32(w[12],7) ^ (rotr32(w[12],18) ^ (w[12] >> 3))) + (rotr32(w[9],17) ^ rotr32(w[9],19) ^ (w[9] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x8cc70208 + w[11];
#rfr     a12, f11
# 0x8cc70208 = ( (0x466<<21) | (0xe0<<11) | (0x208) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 60 +-+-+-+
# R1(12) (w[12] = w[12] + w[5] + (rotr32(w[13],7) ^ (rotr32(w[13],18) ^ (w[13] >> 3))) + (rotr32(w[10],17) ^ rotr32(w[10],19) ^ (w[10] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0x90befffa + w[12];
#rfr     a12, f12
# 0x90befffa = ( (0x484<<21) | (0x7df<<11) | (0x7fa) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 61 +-+-+-+
# R1(13) (w[13] = w[13] + w[6] + (rotr32(w[14],7) ^ (rotr32(w[14],18) ^ (w[14] >> 3))) + (rotr32(w[11],17) ^ rotr32(w[11],19) ^ (w[11] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xa4506ceb + w[13];
#rfr     a12, f13
# 0xa4506ceb = ( (0x522<<21) | (0x20d<<11) | (0x4eb) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 62 +-+-+-+
# R1(14) (w[14] = w[14] + w[7] + (rotr32(w[15],7) ^ (rotr32(w[15],18) ^ (w[15] >> 3))) + (rotr32(w[12],17) ^ rotr32(w[12],19) ^ (w[12] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xbef9a3f7 + w[14];
#rfr     a12, f14
# 0xbef9a3f7 = ( (0x5f6<<21) | (0x734<<11) | (0x3f7) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11



# +-+-+-+ Round 63 +-+-+-+
# R1(15) (w[15] = w[15] + w[8] + (rotr32(w[0],7) ^ (rotr32(w[0],18) ^ (w[0] >> 3))) + (rotr32(w[13],17) ^ rotr32(w[13],19) ^ (w[13] >> 10)))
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

# t1 = h + ( rotr32(e, 6) ^ rotr32(e, 11) ^ rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + 0xc67178f2 + w[15];
#rfr     a12, f15
# 0xc67178f2 = ( (0x632<<21) | (0x62f<<11) | (0xf2) )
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

#  t2 = (rotr32(a, 2) ^ rotr32(a, 13) ^ rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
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

#  h = g; g = f; f = e; e = d + t1; d = c; c = b; b = a; a = t1 + t2;
mov.n   a9, a8
mov.n   a8, a7
mov.n   a7, a6
add.n   a6, a5, a10
mov.n   a5, a4
mov.n   a4, a3
mov.n   a3, a2
add.n   a2, a10, a11

# Final adding register calculated value to state[0] - state[7]
# state[0] += a; state[1] += b; state[2] += c; state[3] += d; state[4] += e; state[5] += f; state[6] += g; state[7] += h;
l32i.n  a15, a1, +XT_STK_A2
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


# Restore register A2 to A9 from stack
l32i.n  a2,  a1, +XT_STK_A2
l32i.n  a3,  a1, +XT_STK_A3
l32i.n  a4,  a1, +XT_STK_A4
l32i.n  a5,  a1, +XT_STK_A5
l32i.n  a6,  a1, +XT_STK_A6
l32i.n  a7,  a1, +XT_STK_A7
l32i.n  a8,  a1, +XT_STK_A8
l32i.n  a9,  a1, +XT_STK_A9

retw.n
