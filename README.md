# Assembly Implementation of SHA-256 for ESP32 LX6 Xtensa

This is a pure assembly implementation of the SHA-256 algorithm for the ESP32 LX6 Xtensa CPU (such as the ESP32-WROOM).

The SHA-256 algorithm implementation was taken for BitsyMiner [1] but should be compatible with other projects. I can provid a C-inline version and a pure external assemply version; the external version includes detailed comments within the source code.

The original BitsyMiner SHA-256 implementation is excellent and very fast. Good work!

There are several variations of SHA-256 implementations; some use a ring buffer to store "w" values, as mentioned in Lulu's blog [2].

The ESP32 features 16 visible 32-bit general-purpose registers and several special-purpose registers. It utilizes dual 32-bit Xtensa LX6 cores (PRO_CPU and APP_CPU) running a configurable RISC instruction set with 16-bit (narrow) and 24-bit instructions. The ESP32 LX6 also contains a floating-point unit (FPU) and dedicated crypto hardware.

The instruction set of the LX6 Xtensa [4, 5, 6] is very similar to those of early home computers from the nineties, such as the Motorola 68000 used in the Atari, Amiga, and early Macs.

I will describe the details of the SHA-256 assembly implementation for the ESP32 Xtensa LX6 on a separate page https://github.com/bohnelang/Assembly-Implementation-of-SHA-256-for-ESP32-LX6-Xtensa/blob/main/ESP32_LX6_Xtensa_ASM_Understanding.md.

Although I love the Arduino IDE, I chose the Espressif environment for this project because it includes an ESP32 emulation based on QEMU in combination with the GDB debugger [8]. Furthermore, it comes with a disassembler.

In the QEMU emulation, the assembly implementation is 10% to 15% faster than the C implementation. The primary goal was to use as many registers as possible to avoid memory access. On the LX6 Xtensa, one can use 14 of the general-purpose registers; I also utilized 16 registers from the floating-point unit to store "w" values between rounds.

Due to the fact that ESP32 Wroom contains only one FPU (for both CPUs) you can run this code only on one CPU. 


Register usage:
```
General-purpose register:
a00: Return address
a01: Stackpointer

a02: First paramter: *state and later  second variable a
a03: Second paramter: *block  and later variable b
a04: variable c
a05: variable d
a06: variable e
a07: variable f
a08: variable g
a09: variable h
a10: variable t1
a11: variable t2
a12: temporary variable temp1
a13: temporary variable temp2
a14: temporary variable temp3
a15: temporary variable temp4

Floating point register to store 32-bit w[0-15] ring shift buffer values:
f00: w[00]
f01: w[01]
f02: w[02]
f03: w[03]
f04: w[04]
f05: w[05]
f06: w[06]
f07: w[07]
f08: w[08]
f09: w[09]
f10: w[10]
f11: w[11]
f12: w[12]
f13: w[13]
f14: w[14]
f15: w[15]
```

This was the algorithm I use for assembly implementation. This code itself do has a poor performance in C - although it is a good design plan for assembly implementation:
```
static const uint32_t k[] =
   {0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
   0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
   0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
   0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
   0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
   0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
   0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
   0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};

inline static uint32_t sha256_rotr32(uint32_t value, unsigned int bits) { return (value >> bits) | (value << (32U - bits)); }

static void sha256_compress_ring_sub(uint32_t state[8], const unsigned char block[64])
{
    uint32_t w[16];
    uint32_t a, b, c, d, e, f, g, h;
    uint32_t t1, t2;
    unsigned int t;

    a = state[0];
    b = state[1];
    c = state[2];
    d = state[3];
    e = state[4];
    f = state[5];
    g = state[6];
    h = state[7];

    for (t = 0; t < 64; ++t) {
    
        if (t < 16U) { 
            w[t] =  ((uint32_t)block[t * 4U]      << 24) |   \
                    ((uint32_t)block[t * 4U + 1U] << 16) |   \
                    ((uint32_t)block[t * 4U + 2U] <<  8) |   \
                     (uint32_t)block[t * 4U + 3U];
        } else {
            w[t & 15U] = w[t & 15U] +  w[(t -  7U) & 15U] + \
                (sha256_rotr32(w[(t - 15U) & 15U],  7) ^ sha256_rotr32(w[(t - 15U) & 15U], 18) ^ (w[(t - 15U) & 15U] >> 3)) + \
                (sha256_rotr32(w[(t -  2U) & 15U], 17) ^ sha256_rotr32(w[(t -  2U) & 15U], 19) ^ (w[(t -  2U) & 15U] >> 10));
        }
        
        t1 = w[(t & 15U)] + h + ( sha256_rotr32(e, 6) ^ sha256_rotr32(e, 11) ^ sha256_rotr32(e, 25) ) + ( (e & f) ^ ((~e) & g) ) + k[t] ;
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
```

[1] https://github.com/guerote/BitsyMiner

[2] https://lucidar.me/en/dev-c-cpp/sha-256-in-c-cpp/

[3] https://asmonite.com/de/instr-xtensa.html

[4] https://users.utcluj.ro/~rdanescu/dmp_c10.pdf

[5] https://www.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/silicon-solutions/compute-ip/isa-summary.pdf

[6] https://www.tme.eu/Document/b1ecc6f2da6e49ce6542a7fbedcc5775/esp32_technical_reference_manual_en.pdf&ved=2ahUKEwiopouy2-GYAxVjdzAJHb8EMO4QFnoECDIQAQ&usg=AOvVaw2Q5m4aJ-HuTpKxavmNRrnd

[7] https://www.espressif.com/

[8] https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-guides/tools/qemu.html
