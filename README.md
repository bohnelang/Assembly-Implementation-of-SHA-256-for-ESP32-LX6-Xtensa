# Assembly-Implementation-of-SHA-256-for-ESP32-LX6-Xtensa

This is a pure assembly implementation of the SHA-256 algorithm for the ESP32 LX6 Xtensa CPU (such as the ESP32-WROOM).

The SHA-256 algorithm implementation was taken for BitsyMiner [1] but should be compatible with other projects. I have provided both a C-inline version and a pure external version; the external version includes detailed comments within the source code.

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
A00: Return address
A01: Stackpointer

A02: First paramter: *state and later  second variable a
A03: Second paramter: *block  and later variable b
A04: variable c
A05: variable d
A06: variable e
A07: variable f
A08: variable g
A09: variable h
A10: variable t1
A11: variable t2
A12: temporary variable temp1
A13: temporary variable temp2
A14: temporary variable temp3
A15: temporary variable temp4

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


[1] https://github.com/guerote/BitsyMiner

[2] https://lucidar.me/en/dev-c-cpp/sha-256-in-c-cpp/

[3] https://asmonite.com/de/instr-xtensa.html

[4] https://users.utcluj.ro/~rdanescu/dmp_c10.pdf

[5] https://www.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/silicon-solutions/compute-ip/isa-summary.pdf

[6] https://www.tme.eu/Document/b1ecc6f2da6e49ce6542a7fbedcc5775/esp32_technical_reference_manual_en.pdf&ved=2ahUKEwiopouy2-GYAxVjdzAJHb8EMO4QFnoECDIQAQ&usg=AOvVaw2Q5m4aJ-HuTpKxavmNRrnd

[7] https://www.espressif.com/

[8] https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-guides/tools/qemu.html
