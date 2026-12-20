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

_Static_assert(sizeof(hash_block) == 80,
               "hash_block muss genau 80 Byte gross sein");

#endif

#ifndef MINER_SHA256_H
#define MINER_SHA256_H

typedef union {
    uint32_t hash[8];
    unsigned char bytes[32];
} miner_sha256_hash;


#endif
