; Assignment 1: Numeric Data Inspector (NASM, x86-64, SASM)
; No console output: results are checked in the SASM debugger.

default rel

section .data

section .bss

section .text
global main

main:
    mov rbp, rsp                    ; for correct debugging

    xor eax, eax                    ; return 0
    ret
