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
    ; copies of the loaded values
    qword_copy          resq 1
    first_copy          resq 1
    second_copy         resq 1
    dword_copy          resd 1
    word_copy           resw 1
    byte_copy           resb 1

    alignb 8

    ; arithmetic results
    sum_result          resq 1
    difference_result   resq 1
    product_result      resq 1
    quotient_result     resq 1
    remainder_result    resq 1
    scaled_result       resq 1
    signed_sum_result   resq 1

section .text
global main

main:
    mov rbp, rsp                    ; for correct debugging

    ; Part B, Task 1: memory -> registers
    movzx rax, byte [byte_value]    ; upper bits are filled with zeros
    movzx rcx, word [word_value]
    mov   edx, dword [dword_value]  ; writing EDX clears the upper half of RDX
    mov   r8,  [qword_value]
    mov   r9,  [first_number]
    mov   r10, [second_number]

    ; Part B, Task 2: registers -> .bss
    ; the register size decides how many bytes are written
    mov [byte_copy],   al
    mov [word_copy],   cx
    mov [dword_copy],  edx
    mov [qword_copy],  r8
    mov [first_copy],  r9
    mov [second_copy], r10

    ; Part C: addition
    mov  rax, r9
    add  rax, r10
    mov  [sum_result], rax

    ; subtraction
    mov  rax, r9
    sub  rax, [second_number]
    mov  [difference_result], rax

    ; multiplication
    mov  rax, r9
    imul rax, r10
    mov  [product_result], rax

    imul rax, r9, MULTIPLIER
    mov  [scaled_result], rax

    ; unsigned division: RDX:RAX / R10
    mov  rax, r9
    xor  edx, edx                   ; upper half of the dividend must be 0
    div  r10                        ; RAX = quotient, RDX = remainder
    mov  [quotient_result], rax
    mov  [remainder_result], rdx

    ; signed addition: ADD also works for two's complement numbers
    mov  rax, [signed_number]
    add  rax, r10
    mov  [signed_sum_result], rax

    xor eax, eax                    ; return 0
    ret
