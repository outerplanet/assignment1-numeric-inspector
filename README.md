# Assignment 1: Numeric Data Inspector

Student: Oraz Issabekov, group IT-2606
Course: Assembly Programming
Source code: [src/numeric_inspector.asm](src/numeric_inspector.asm)

## A. Project Overview

This is the first assignment of the course. The goal is to learn how numbers are stored in memory and how the processor works with them.

Numeric Data Inspector is a small program in NASM. It does not print anything. All results are saved in memory and checked in the SASM debugger.

The program:

- declares 7 variables of different sizes and 1 constant
- loads the values from memory into registers
- saves copies of the values in other memory variables
- does addition, subtraction, multiplication and division
- does one operation with a negative number

## B. Environment and Program Structure

I used SASM on Windows with the NASM assembler (version 2.15.05) in x64 mode.

The program has three sections:

- `.data` is for variables that have a start value.
- `.bss` is for empty variables. We only reserve the space, and the results are saved there.
- `.text` is for the code.

The program starts from the label `main`. The line `global main` makes this label visible to the linker. At the end, the program puts 0 in RAX and uses `ret`, which is the same as `return 0` in C++.

Registers are small and very fast storage inside the CPU. Memory is much bigger but slower, and every byte in it has an address. The calculations in this program are done in registers, and memory keeps the variables. One `MOV` cannot copy from memory to memory, so the value goes to a register first.

## C. Data Representation

### Variables and sizes

- `db` is 1 byte: `byte_value`
- `dw` is 2 bytes: `word_value`
- `dd` is 4 bytes: `dword_value`
- `dq` is 8 bytes: `qword_value`, `first_number`, `second_number`, `signed_number`

All of them create a variable, the difference is only the size.

Some values in hex and binary:

- 42 = `0x2A` = `0010 1010`
- 125 = `0x7D` = `0111 1101`
- 8 = `0x08` = `0000 1000`
- 0x1234 = `0001 0010 0011 0100`

A variable has a place in memory and the program can change it. A constant (`MULTIPLIER equ 3`) has no place in memory. NASM just puts the number 3 in the code instead of the name, so it cannot be changed when the program runs.

### Questions

**1. What is the difference between binary, decimal, and hexadecimal?**
They have different bases. Binary has base 2 (digits 0 and 1), decimal has base 10 (0-9) and hexadecimal has base 16 (0-9 and A-F). Computers use binary. Hex is a short way to write binary, because one hex digit is 4 bits.

**2. Convert 42 to binary and hexadecimal.**
42 = 32 + 8 + 2, so in binary it is `101010`. In hex it is `2A`, because 2 * 16 + 10 = 42.

**3. How many bits are in a byte, word, doubleword, and quadword?**
8, 16, 32 and 64 bits.

**4. What is the difference between signed and unsigned integers?**
Unsigned numbers can only be zero or positive. Signed numbers can also be negative. For example, one byte can be 0 to 255 if it is unsigned, and -128 to 127 if it is signed. The bits are the same, only the meaning is different.

**5. How is a negative integer represented using two's complement?**
Take the positive number, invert all bits and add 1. Example for -37 (last 8 bits):

```
 37     = 0010 0101
invert  = 1101 1010
add 1   = 1101 1011 = 0xDB
```

In 64 bits all the other bits are 1, so it is `0xFFFFFFFFFFFFFFDB`.

**6. Why does x86-64 use little-endian?**
Mostly for compatibility, because older Intel processors used it too. It is also useful that the lowest byte is always at the first address, so we can read a smaller part of the number from the same address.

In little-endian the lowest byte is stored first. `qword_value` is `0x1122334455667788`, and its bytes in memory are `88 77 66 55 44 33 22 11`.

**7. What is the difference between a CPU register and a memory location?**
A register is inside the CPU, it has a name (for example RAX) and it is very fast. There are only 16 general-purpose registers. A memory location is in RAM, it has an address, and it is slower, but there is much more memory.

**8. What happens when a value is loaded into a 64-bit register using MOVZX?**
The small value goes to the lower bits of the register and all the upper bits become 0. For example, after `movzx rax, byte [byte_value]` RAX is `0x000000000000002A`.

**9. What is the difference between MOV and MOVZX?**
`MOV` copies a value when both sides have the same size. `MOVZX` copies a smaller value into a bigger register and fills the rest with zeros.

**10. What is the role of the instruction pointer and general-purpose registers?**
The instruction pointer (RIP) has the address of the next instruction, so the CPU knows what to do next. General-purpose registers keep the numbers and addresses that the program is working with.

## D. Implementation and Results

### Data transfer

- `byte_value` and `word_value` are loaded with `MOVZX`, because they are smaller than the 64-bit register.
- `dword_value` is loaded with `mov edx, dword [dword_value]`. When we write to EDX, the upper half of RDX becomes 0 automatically, so `MOVZX` is not needed.
- The 8-byte values are loaded with a normal `MOV`.

Then the values are saved in `.bss`. The register size shows how many bytes are saved (AL is 1 byte, CX is 2, EDX is 4, R8 is 8).

`add rax, r10` uses only registers. `sub rax, [second_number]` reads the second value from memory.

### Arithmetic

- `ADD` and `SUB` change the first operand, so 125 is copied to RAX before each operation.
- `IMUL` is used for 125 * 8, and also for 125 * 3 with the constant.
- `DIV` divides RDX:RAX, so RDX must be 0 before it (`xor edx, edx`). The quotient goes to RAX and the remainder to RDX.
- For -37 + 8 the same `ADD` is used, because two's complement works for negative numbers too.

### Results

I compared the expected results with the values in the SASM debugger. SASM shows 8-byte values in brackets, like `{133}`.

| Variable | Expected | Actual |
|---|---|---|
| byte_copy | 0x2A | 0x2A |
| word_copy | 0x1234 | 0x1234 |
| dword_copy | 0x12345678 | 0x12345678 |
| qword_copy | 0x1122334455667788 | 0x1122334455667788 |
| first_copy | 125 | 125 |
| second_copy | 8 | 8 |
| sum_result (125 + 8) | 133 | 133 |
| difference_result (125 - 8) | 117 | 117 |
| product_result (125 * 8) | 1000 | 1000 |
| quotient_result (125 / 8) | 15 | 15 |
| remainder_result | 5 | 5 |
| scaled_result (125 * 3) | 375 | 375 |
| signed_sum_result (-37 + 8) | -29 | -29 (0xFFFFFFFFFFFFFFE3) |

All results are correct.

### Screenshots

The program was built and finished without errors:

![Build](docs/screenshots/01_build_ok.png)

Registers after loading the values:

![Registers after loading](docs/screenshots/02_registers_after_load.png)

After division RAX = 15 and RDX = 5:

![Registers after division](docs/screenshots/03_registers_after_div.png)

After the signed addition RAX = -29:

![Signed addition](docs/screenshots/04_registers_signed.png)

All variables in memory at the end of the program:

![Memory](docs/screenshots/05_memory_results.png)

## E. Instructions to Assemble and Run

1. Install SASM. NASM is already included in it.
2. Open the settings and go to the Build tab. Choose x64 mode and the NASM assembler.
3. Open the file `src/numeric_inspector.asm`.
4. Press Ctrl+F9 to build and F9 to run. The output is empty, this is normal.
5. To check the values, put a breakpoint on the line `xor eax, eax` and press F5. Press F5 again to go to the breakpoint.
6. Press Ctrl+R to see the registers and Ctrl+M to see the memory. In the memory window write the name of a variable and choose its size (b, w, d or q).

## F. Reflection

I usually write in TypeScript, so assembly was very new for me. At first I did not understand even the simple line `xor rax, rax`. Now I know that it is just a way to make RAX zero, and that the value in RAX is what the program returns. In my practice file I wrote `xor rax` with only one operand, and another time I typed `m ov` instead of `mov` and got the error "instruction expected". The assembler does not forgive small mistakes, but it shows the line number, so they were easy to find.

The biggest difference from TypeScript is that everything is done in very small steps. In TypeScript I can write `(a + b) * a - b` in one line. In assembly I need to copy the value to a register, add, multiply and subtract separately. I also have to think about the size of the data and which register I use. Memory keeps the data, registers are used for the work, and instructions move the data between them and change it.
