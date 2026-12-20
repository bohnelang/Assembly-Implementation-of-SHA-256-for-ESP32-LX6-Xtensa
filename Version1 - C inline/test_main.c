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

#include "sha256.h"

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



void sha256_transform3(miner_sha256_hash *ctx, unsigned char *msg);
void sha2563(miner_sha256_hash *ctx, unsigned char *msg, size_t len);
void sha256midstate3(miner_sha256_hash *ctx, hash_block *hb);
bool sha256header3(miner_sha256_hash *midpoint, miner_sha256_hash *ctx, hash_block *hb);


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

    sha256_transform3(&ctx, block);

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

        sha2563(&ctx, (unsigned char *)tests[i].message, len);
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

    sha256midstate3(&midpoint, hb);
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

    sha256midstate3(&midpoint, hb);

    for (i = 0; i < 1000000U; ++i) {
        hb->nonce = startNonce + i;

        if (sha256header3(&midpoint, &result, hb)) {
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
