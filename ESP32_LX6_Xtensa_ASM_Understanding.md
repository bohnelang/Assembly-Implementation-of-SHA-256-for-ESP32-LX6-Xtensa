# Understanding how ESP32 LX6 Xtensa is working

The ESP32 Wroom LX6 Xtensa is a double core CPU with one FPU and some special registers. The instructionset contains 16-bit (narrow) and 24-bit instructions. 

## Register and frame shift
The CPU has  16 visible 32-bit general-purpose. Alls in all the CPU has 64  general-purpose register that shifts with a function call and with the entry instruction. The retw instruction shifts the register view back. Very special ist that register a0 and a1 are always the same. They contains the return address and stackpoint. Nerver touch them! These two registers are not shifted.

Examples
```
64 registers:

A00|A01|A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15|A16|A17|A18|A19|A20|A21|A22|A23|A24|A25|A26|A27|A28|A29|A30|...|A60|A61|A62|A63
```

You start with 16 registers:
```
A00|A01|A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15
```
And you want to pass two paramter to the function. then you have to load them into register a10 and a11. Then make a call8 and with the entry instruction the registers frame shify by 8 registers (call8).
```
A00|A01|A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15
```
call8 and entry and retw.n
```
A00|A01|A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15|A16|A17|A18|A19|A20|A21|A22|A23|A24|A25|A26|A27|A28|A29|A30|...|A60
---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+---+
A00|A01|A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15
Paramter                                 v   v
A00|A01|                               |A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15
Paramter                                                 v   v
and a second call4 creates this:                         v   v
A00|A01|                                               |A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15

the retw.n instruction shifts the frame back.            v   v
A00|A01|                               |A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15
Return value                             v   v
A00|A01|A02|A03|A04|A05|A06|A07|A08|A09|A10|A12|A13|A14|A15

```
In the function the parameter are in a02 and a03 register. Do the same with return values. Laod them to a2 and after the retw instrucntion fetch them from register a10.

## 16-bit (narrow) and 24-bit instructions
The CPU can use 16-bit and 24-bit instructions and the following example points this out:

This is an example of a 16-bit instruction. This is indicated by the .n 
``
668a            add.n   a6, a6, a8
``

This is an example of a 24-bit instruction:
``
166142          s32i    a4, a1, 88
``

When disasembling binary code this comes clear:
```
400d7267:       109bc0          and     a9, a11, a12
400d726a:       308890          xor     a8, a8, a9
400d726d:       668a            add.n   a6, a6, a8
400d726f:       331b            addi.n  a3, a3, 1
400d7271:       166142          s32i    a4, a1, 88
400d7274:       102182          l32i    a8, a1, 64
400d7277:       156182          s32i    a8, a1, 84
```
The more 16-bit instructions you use the more commands can be load in instruction pipeline.

## Loading 32-bit constant values to register
Unfortunately you cannot load a 32-bit value directly with one command into a register. 
E.g you want to load 0xab1c5ed5 to register a4 = ( (0x558<<21) + (0x38b<<11) + (0x6d5) )

You have three options:
1) Use the movi instruction:
```
movi a4, 0xab1c5ed5
```
The compiler will create a literal in the literal pool and will use l32r instruction instead

2) Create a literal pool with literals and use l32r
```
.section .iram1, "ax"
.section .text
.align 4
.literal_position
.literal L_0xab1c5ed5, 0xab1c5ed5
[...]
l32r    a4, L_0xab1c5ed5
```
3) Use the 12-bit value of nativ movi instrution: 0xab1c5ed5 ist a 32-bit value that can be split into 10-bit, 11-bit and 11-bit value:
0xab1c5ed5 = ( (0x558<<21) + (0x38b<<11) + (0x6d5) ) All in all you need one  register to load value.
```
# 0xab1c5ed5 = ( (0x558<<10+11) + (0x38b<<11) + (0x6d5) )
movi    a2, 0x6d5        
slli    a2, a2, 10      
addi    a2, a2, 0x38b    
slli    a2, a2, 11        
addi    a2, a2, 0x6d5
```
The advantage of this 5 liner is that you do not wait for bus communication from memory. All instructions can run with 1 cycle each in pipeline and on qemu it is as fast as one l32r instruction

4) Disabled on Lx6: Const16
To load the 32-bit value 0x1234ABCD into register a2, you feed the upper 16 bits first, followed by the lower 16 bits:
```
const16 a2, 0x1234    # a2 becomes 0xXXXX1234 (upper 16 bits are previous lower bits)
const16 a2, 0xABCD    # 0x1234 shifts left by 16 bits; a2 becomes 0x1234ABCD
```
Under the hood, the processor performs the following bitwise operation:
``AR[at] = (AR[at][15:0] << 16) | imm16``
While CONST16 is part of the broader Xtensa ISA, it is an optional configuration feature and is disabled on standard Espressif ESP32 (Xtensa LX6) chips.

## Rotate with the Funnel Shifter
The Funnel Shifter is a 64-bit shift with 32-bit operands and results,
The ESP32 LX6 can use its Funnel Shifter for rotation: The ssai instruction loads a value and the src instruction rotates. The trick is that the shift is done within a virtual 64-bit register:

E.g: 
``a4=11223344`` and you want to rotate. Thus the src a13, a2, a2 instruction view at a virtual 64-bit register with ``[a4|a4] = [11223344|11223344]``. With a shifting the view moved within this virtual register: ``[1122|33441122|3344]`` and the result is load into a13 
```
ssai    16
src     a13, a2, a2
```

## Or instead of mov
The compiler uses often the ``or`` instruction to move values from one register to another. ``or a3, a4, a4`` instrad of ``mov a3, a4``.

## Avoid rfr and use the value in next instruction
Reading from rfr can cause a pipline stall if register is used in next line. Thus if you can, resort code.
```
Good:
# R1(7) (w[7] = w[7] + w[0] + (RROT(w[8],7) ^ (RROT(w[8],18) ^ (w[8] >> 3))) + (RROT(w[5],17) ^ RROT(w[5],19) ^ (w[5] >> 10)))
rfr     a12, f7         <<
rfr     a13, f0        <<<< 
add.n   a12, a12, a13  <<<<
rfr     a13, f8        <<<<
ssai    7
src     a14, a13, a13  <<<<
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
rfr     a13, f5        <<<<
ssai    17
src     a14, a13, a13  <<<<
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13
wfr     f7, a12
```

```
Better:
# R1(7) (w[7] = w[7] + (rotr32(w[8],7) ^ (rotr32(w[8],18) ^ (w[8] >> 3))) + (rotr32(w[5],17) ^ rotr32(w[5],19) ^ (w[5] >> 10)) + w[0] )
rfr     a13, f8        <<<<
ssai    7
src     a14, a13, a13  <<<<
ssai    18
src     a15, a13, a13
srli    a13, a13, 3
rfr     a12, f7        <<<<
xor     a13, a13, a15
xor     a13, a13, a14
add     a12, a12, a13  <<<<
rfr     a13, f5
ssai    17
src     a14, a13, a13
ssai    19
src     a15, a13, a13
srli    a13, a13, 10
xor     a13, a13, a15
rfr     a15, f0        <<<<
xor     a13, a13, a14
add.n   a12, a12, a13
add.n   a12, a12, a15  <<<<
wfr     f7, a12
```


