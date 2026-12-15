; Assignment 1: Numeric Data Inspector (NASM, x86-64, SASM)
; No console output: results are checked in the SASM debugger.

default rel

MULTIPLIER equ 3                    ; constant, takes no memory

section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37

section .bss

section .text
global main

main:
    mov rbp, rsp                    ; for correct debugging

    xor eax, eax                    ; return 0
    ret
