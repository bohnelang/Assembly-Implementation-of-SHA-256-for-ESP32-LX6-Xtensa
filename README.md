# Assembly-Implementation-of-SHA-256-for-ESP32-LX6-Xtensa

This is a pure assembly implementation of the SHA-256 algorithm for the ESP32 LX6 Xtensa CPU (such as the ESP32-WROOM).

The SHA-256 algorithm implementation was taken for BitsyMiner [1] but should be compatible with other projects. I have provided both a C-inline version and a pure external version; the external version includes detailed comments within the source code.

The original BitsyMiner SHA-256 implementation is excellent and very fast. Good work!

There are several variations of SHA-256 implementations; some use a ring buffer to store "w" values, as mentioned in Lulu's blog [2].

The ESP32 features 16 visible 32-bit general-purpose registers and several special-purpose registers. It utilizes dual 32-bit Xtensa LX6 cores (PRO_CPU and APP_CPU) running a configurable RISC instruction set with 16-bit (narrow) and 24-bit instructions. The ESP32 LX6 also contains a floating-point unit (FPU) and dedicated crypto hardware.

The instruction set of the LX6 Xtensa [4, 5, 6] is very similar to those of early home computers from the nineties, such as the Motorola 68000 used in the Atari, Amiga, and early Macs.

I will describe the details of the SHA-256 assembly implementation for the ESP32 Xtensa LX6 on a separate page.

Although I love the Arduino IDE, I chose the Espressif environment for this project because it includes an ESP32 emulation based on QEMU in combination with the GDB debugger [8]. Furthermore, it comes with a disassembler.

In the QEMU emulation, the assembly implementation is 10% to 15% faster than the C implementation. The primary goal was to use as many registers as possible to avoid memory access. On the LX6 Xtensa, one can use 14 of the general-purpose registers; I also utilized 16 registers from the floating-point unit to store "w" values between rounds.

Due to the fact that ESP32 Wroom contains only one FPU (for both CPUs) you can rund this code only on one CPU. 


[1] https://github.com/guerote/BitsyMiner

[2] https://lucidar.me/en/dev-c-cpp/sha-256-in-c-cpp/

[3] https://asmonite.com/de/instr-xtensa.html

[4] https://users.utcluj.ro/~rdanescu/dmp_c10.pdf

[5] https://www.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/silicon-solutions/compute-ip/isa-summary.pdf

[6] https://www.tme.eu/Document/b1ecc6f2da6e49ce6542a7fbedcc5775/esp32_technical_reference_manual_en.pdf&ved=2ahUKEwiopouy2-GYAxVjdzAJHb8EMO4QFnoECDIQAQ&usg=AOvVaw2Q5m4aJ-HuTpKxavmNRrnd

[7] https://www.espressif.com/

[8] https://docs.espressif.com/projects/esp-idf/en/stable/esp32/api-guides/tools/qemu.html
