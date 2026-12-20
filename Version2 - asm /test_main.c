/*
 * BitsyMiner SHA-256 C test
 * Converted from the supplied C++ source.
 *
 * Build for Linux:
 *   gcc -std=c11 -O2 test_sha256.c -o test_sha256
 *   gcc -std=c11 -O2 -Wall -Wextra -Wpedantic  test_sha256_ringbuffer.c -o test_sha256
 * For ESP-IDF, compile as a component source file. app_main()
 * is provided when ESP_PLATFORM is defined.
 */

#include <stdio.h>
#include <stdint.h>
#include <stddef.h>
#include <stdbool.h>
#include <string.h>
#include <inttypes.h>
#include <string.h>

// Ring: 31275 Taktzyklen


static inline uint32_t read_rng_asm(void) {
    uint32_t rng_val;
    uint32_t rng_addr = 0x3FF75144;

    __asm__ __volatile__ (
        "l32i.n %0, %1, 0 \n\t"
        "memw             \n\t"
        : "=r" (rng_val)
        : "r" (rng_addr)
    );

    return rng_val;
}




static inline uint32_t get_ccount(void) {
    uint32_t ccount;
    __asm__ __volatile__("rsr %0, ccount" : "=a"(ccount));
    return ccount;
}
/*
========== TEST sha256 ==========
CCount = 720597959 - 720559393 = 38566

Nachricht:
BitsyMiner: e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
PASS
CCount = 722685088 - 722541435 = 143653

Nachricht: abc
BitsyMiner: ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
PASS
CCount = 723830910 - 723798523 = 32387

Nachricht: hello world
BitsyMiner: b94d27b9934d3e08a52e52d7da7dabfac484efe37a5380ee9088f7ace2efcde9
PASS
CCount = 724713273 - 724681358 = 31915


========== TEST sha256 ==========
CCount = 732018910 - 732013559 = 5351

Nachricht:
BitsyMiner: e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
PASS
CCount = 733101015 - 733096069 = 4946

Nachricht: abc
BitsyMiner: ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
PASS
CCount = 733794646 - 733789846 = 4800

Nachricht: hello world
BitsyMiner: b94d27b9934d3e08a52e52d7da7dabfac484efe37a5380ee9088f7ace2efcde9
PASS
CCount = 734304540 - 734299687 = 4853

*/


#ifndef MINER_H
#define MINER_H

typedef struct {
    uint32_t version;
    unsigned char prev_hash[32];
    unsigned char merkle_root[32];
    uint32_t timestamp;
    uint32_t difficulty;
    uint32_t nonce;
} hash_block;

_Static_assert(sizeof(hash_block) == 80, "hash_block muss genau 80 Byte gross sein");

#endif

#ifndef MINER_SHA256_H
#define MINER_SHA256_H

typedef union {
    uint32_t hash[8];
    unsigned char bytes[32];
} miner_sha256_hash;

void sha256_transform(miner_sha256_hash *ctx, unsigned char *msg);
void sha256(miner_sha256_hash *ctx, unsigned char *msg, size_t len);
void sha256midstate(miner_sha256_hash *ctx, hash_block *hb);
bool sha256header(miner_sha256_hash *midpoint,
                  miner_sha256_hash *ctx,
                  hash_block *hb);

#endif

//#define BYTESWAP32(z) ((uint32_t)((((uint32_t)(z) & 0x000000FFU) << 24) | (((uint32_t)(z) & 0x0000FF00U) << 8) | (((uint32_t)(z) & 0x00FF0000U) >> 8) | (((uint32_t)(z) & 0xFF000000U) >> 24)))
#define BYTESWAP32(z) ( __builtin_bswap32(z) )

#define WORD uint32_t

static const WORD h0 = 0x6a09e667;
static const WORD h1 = 0xbb67ae85;
static const WORD h2 = 0x3c6ef372;
static const WORD h3 = 0xa54ff53a;
static const WORD h4 = 0x510e527f;
static const WORD h5 = 0x9b05688c;
static const WORD h6 = 0x1f83d9ab;
static const WORD h7 = 0x5be0cd19;

//static unsigned long k[] =
static const uint32_t k[] =
   {0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
   0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
   0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
   0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
   0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
   0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
   0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
   0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};


/* 16-word circular message schedule: each W[t] replaces W[t-16]. */

/* --------------------------------------------------
 * SHA-256 compression using a 16-word circular buffer.
 * W[t] overwrites W[t-16] after its old value is consumed.
 * -------------------------------------------------- */
static uint32_t sha256_rotr32(uint32_t value, unsigned int bits) { return (value >> bits) | (value << (32U - bits)); }

#define RX(t) w[t & 15U] = w[t & 15U] +  w[(t -  7U) & 15U] + (sha256_rotr32(w[(t - 15U) & 15U], 7) ^ sha256_rotr32(w[(t - 15U) & 15U], 18) ^ (w[(t - 15U) & 15U] >> 3))   +  (sha256_rotr32( w[(t -  2U) & 15U], 17) ^ sha256_rotr32( w[(t -  2U) & 15U], 19) ^ ( w[(t -  2U) & 15U] >> 10));

extern  void sha256_esp32_lx6_asm_sw(uint32_t state[8], const unsigned char block[64]);

static void sha256_compress_ring_sub(uint32_t state[8], const unsigned char block[64])
{
    uint32_t w[16];
    uint32_t a, b, c, d, e, f, g, h;
    uint32_t t1, t2;
    unsigned int t;

    for (t = 0; t < 16; ++t) {
        const unsigned int j = t * 4U;
        w[t] = ((uint32_t)block[j] << 24) | ((uint32_t)block[j + 1U] << 16) | ((uint32_t)block[j + 2U] << 8) | (uint32_t)block[j + 3U];
    }

    a = state[0];
    b = state[1];
    c = state[2];
    d = state[3];
    e = state[4];
    f = state[5];
    g = state[6];
    h = state[7];

    for (t = 0; t < 64; ++t) {

        if (t >= 16U) { RX(t); }

        t1 = h + ( sha256_rotr32(e, 6) ^ sha256_rotr32(e, 11) ^ sha256_rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + k[t] + w[(t & 15U)];

        t2 = (sha256_rotr32(a, 2) ^ sha256_rotr32(a, 13) ^ sha256_rotr32(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));

        h = g;
        g = f;
        f = e;
        e = d + t1;
        d = c;
        c = b;
        b = a;
        a = t1 + t2;
    }

    state[0] += a;
    state[1] += b;
    state[2] += c;
    state[3] += d;
    state[4] += e;
    state[5] += f;
    state[6] += g;
    state[7] += h;
}

static void sha256_store_be32(unsigned char *dst, uint32_t value)
{
    dst[0] = (unsigned char)(value >> 24);
    dst[1] = (unsigned char)(value >> 16);
    dst[2] = (unsigned char)(value >> 8);
    dst[3] = (unsigned char)value;
}

/*
400d7414 <sha256_transform>:
400d7414:       004136          entry   a1, 32
400d7417:       206220          or      a6, a2, a2
400d741a:       207330          or      a7, a3, a3
400d741d:       03eaa0          rsr.ccount      a10
400d7420:       004ed5          call4   400d7910 <sha256_esp32_lx6_asm_sw>
400d7423:       03eab0          rsr.ccount      a11
400d7426:       c0dba0          sub     a13, a11, a10
400d7429:       0acd            mov.n   a12, a10
400d742b:       e516a1          l32r    a10, 400d0884 <_stext+0x864> (3f405a68 <_esysev_shdn_end+0x521c>)
400d742e:       096be5          call8   400e0aec <printf>
400d7431:       f01d            retw.n
*/


static void sha256_compress_ring(uint32_t state[8], const unsigned char block[64])
{


        uint32_t c1 = get_ccount();

#define _XTENSA_

#ifdef  _XTENSA_
        sha256_esp32_lx6_asm_sw(state, block);
#else
        sha256_compress_ring_sub(state, block);
#endif

        uint32_t c2 = get_ccount();

        //printf("Taktzyklen: %ld\n", (signed long int) (c2-c1));
        //printf(">%x %x \n", (int)&state[0],(int)&block[0]);

}

void sha256_transform(miner_sha256_hash *ctx, unsigned char *msg)
{
        sha256_compress_ring(ctx->hash, msg);
}


void sha256(miner_sha256_hash *ctx, unsigned char* msg, size_t len) {

    ctx->hash[0] = h0;
    ctx->hash[1] = h1;
    ctx->hash[2] = h2;
    ctx->hash[3] = h3;
    ctx->hash[4] = h4;
    ctx->hash[5] = h5;
    ctx->hash[6] = h6;
    ctx->hash[7] = h7;

    unsigned char m[64] = {0};
    WORD i, j;
    size_t remain = len % 64;
    size_t total_len = len - remain;

    for(i = 0; i < total_len; i+= 64) { sha256_transform(ctx, &msg[i]); }

    for(i = total_len, j = 0;i < len; ++i, ++j) { m[j] = msg[i]; }
    m[j++] = 0x80;

    if(j > 56) {
       sha256_transform(ctx, m);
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

    sha256_transform(ctx, m);

    ctx->hash[0] = BYTESWAP32(ctx->hash[0]);
    ctx->hash[1] = BYTESWAP32(ctx->hash[1]);
    ctx->hash[2] = BYTESWAP32(ctx->hash[2]);
    ctx->hash[3] = BYTESWAP32(ctx->hash[3]);
    ctx->hash[4] = BYTESWAP32(ctx->hash[4]);
    ctx->hash[5] = BYTESWAP32(ctx->hash[5]);
    ctx->hash[6] = BYTESWAP32(ctx->hash[6]);
    ctx->hash[7] = BYTESWAP32(ctx->hash[7]);

}


void sha256midstate(miner_sha256_hash *ctx, hash_block *hb)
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

bool sha256header(miner_sha256_hash *midpoint,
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



/* --------------------------------------------------
 * Hash als Hex-String ausgeben
 * -------------------------------------------------- */

static void hashToString(const miner_sha256_hash *ctx, char output[65])
{
    size_t i;

    for (i = 0; i < 32; ++i) {
        (void)snprintf(&output[i * 2], 3, "%02x",
                       (unsigned int)ctx->bytes[i]);
    }
    output[64] = '\0';
}


/* --------------------------------------------------
 * Test 1: sha256_transform()
 * -------------------------------------------------- */

static bool testTransform(void)
{
    miner_sha256_hash ctx;
    const uint32_t initial[8] = {
        0x6a09e667, 0xbb67ae85,
        0x3c6ef372, 0xa54ff53a,
        0x510e527f, 0x9b05688c,
        0x1f83d9ab, 0x5be0cd19
    };
    const uint32_t expected[8] = {
        0xba7816bf, 0x8f01cfea,
        0x414140de, 0x5dae2223,
        0xb00361a3, 0x96177a9c,
        0xb410ff61, 0xf20015ad
    };
    unsigned char block[64] = {0};
    bool result = true;
    int i;

    printf("\n========== TEST sha256_transform ==========\n");

    memcpy(ctx.hash, initial, sizeof(initial));

    block[0] = 'a';
    block[1] = 'b';
    block[2] = 'c';
    block[3] = 0x80;
    block[63] = 24;

    sha256_transform(&ctx, block);

    for (i = 0; i < 8; ++i) {
        printf("Wort %d: %08" PRIx32 " / %08" PRIx32,
               i, ctx.hash[i], expected[i]);

        if (ctx.hash[i] != expected[i]) {
            printf(" FAIL\n");
            result = false;
        } else {
            printf(" PASS\n");
        }
    }

    return result;
}

/* --------------------------------------------------
 * Test 2: sha256()
 * -------------------------------------------------- */

typedef struct {
    const char *message;
    const char *expected;
} TestVector;

static bool testSHA256(void)
{
    static const TestVector tests[] = {
        {
            "",
            "e3b0c44298fc1c149afbf4c8996fb924"
            "27ae41e4649b934ca495991b7852b855"
        },
        {
            "abc",
            "ba7816bf8f01cfea414140de5dae2223"
            "b00361a396177a9cb410ff61f20015ad"
        },
        {
            "hello world",
            "b94d27b9934d3e08a52e52d7da7dabfa"
            "c484efe37a5380ee9088f7ace2efcde9"
        },
        {
            "The quick brown fox jumps over the lazy dog",
            "d7a8fbb307d7809469ca9abcb0082e4f"
            "8d5651e46d3cdb762d02d0bf37c9e592"
        }
    };

    bool allOK = true;
    size_t i;

    printf("\n========== TEST sha256 ==========\n");

    for (i = 0; i < sizeof(tests) / sizeof(tests[0]); ++i) {
        miner_sha256_hash ctx;
        char actual[65];
        size_t len = strlen(tests[i].message);
        bool result;

        sha256(&ctx, (unsigned char *)tests[i].message, len);
        hashToString(&ctx, actual);
        result = strcmp(actual, tests[i].expected) == 0;

        printf("\nNachricht: %s\n", tests[i].message);
        printf("BitsyMiner: %s\n", actual);
        printf("%s\n", result ? "PASS" : "FAIL");

        if (!result) {
            allOK = false;
        }
    }

    return allOK;
}

/* --------------------------------------------------
 * Test 3: sha256midstate()
 * -------------------------------------------------- */

static bool testMidstate(hash_block *hb)
{
    miner_sha256_hash midpoint;
    char actual[65];
    static const char expected[] =
        "fd23c7d08c760a9471dcb4f0ac12f89b"
        "172d0876c864561f5fd9b3316a900e77";
    bool result;

    printf("\n========== TEST sha256midstate ==========\n");

    sha256midstate(&midpoint, hb);
    hashToString(&midpoint, actual);

    printf("BitsyMiner: %s\n", actual);
    printf("Referenz  : %s\n", expected);

    result = strcmp(actual, expected) == 0;
    printf("%s\n", result ? "PASS" : "FAIL");

    return result;
}

/* --------------------------------------------------
 * Test 4: sha256header()
 * -------------------------------------------------- */

static bool testHeader(hash_block *hb)
{
    miner_sha256_hash midpoint;
    miner_sha256_hash result;
    uint32_t startNonce = hb->nonce;
    uint32_t i;
    bool found = false;
    char actual[65];

    static const char expected[] =
        "b312f87b8723b0af1529cfe7ead4257d"
        "d4202cee9bba785d024f8e82e99c0000";

    printf("\n========== TEST sha256header ==========\n");

    sha256midstate(&midpoint, hb);

    for (i = 0; i < 1000000U; ++i) {
        hb->nonce = startNonce + i;

        if (sha256header(&midpoint, &result, hb)) {
            found = true;
            break;
        }
    }

    if (!found) {
        printf("Kein passender Nonce gefunden!\n");
        return false;
    }

    printf("Nonce gefunden: %" PRIu32 "\n", hb->nonce);

    hashToString(&result, actual);

    printf("BitsyMiner: %s\n", actual);
    printf("Referenz  : %s\n", expected);

    found = strcmp(actual, expected) == 0;
    printf("%s\n", found ? "PASS" : "FAIL");

    return found;
}

/* --------------------------------------------------
 * Test runner
 * -------------------------------------------------- */

static int runAllTests(void)
{
    int passed = 0;
    int failed = 0;
    bool ok;
    hash_block hb = {0};
    int i;

    ok = testTransform();
    if (ok) ++passed; else ++failed;

    ok = testSHA256();
    if (ok) ++passed; else ++failed;

    hb.version = 0x20000000U;

    for (i = 0; i < 32; ++i) {
        hb.prev_hash[i] = (unsigned char)i;
        hb.merkle_root[i] = (unsigned char)(255 - i);
    }

    hb.timestamp = 1700000000U;
    hb.difficulty = 0x1d00ffffU;
    hb.nonce = 0;

    ok = testMidstate(&hb);
    if (ok) ++passed; else ++failed;

    ok = testHeader(&hb);
    if (ok) ++passed; else ++failed;

    printf("\n================================\n");
    printf("Testergebnis:\n");
    printf("PASS: %d\n", passed);
    printf("FAIL: %d\n", failed);
    printf("================================\n");

    return failed ? 1 : 0;
}

#ifdef ESP_PLATFORM
void app_main(void)
{
        printf("RNG %ld\n",(unsigned long int) read_rng_asm());
    (void)runAllTests();
}
#else
int main(void)
{
    return runAllTests();
}
#endif

