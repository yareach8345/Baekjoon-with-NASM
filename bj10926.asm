STDIN equ 0x00
STDOUT equ 0x01

SYS_READ equ 0x00
SYS_WRITE equ 0x01

section .bss
    buf resb 64
    buf_size equ $ - buf

section .text

global main
main:
    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, buf
    mov rdx, buf_size
    syscall

    add rsi, rax
    mov byte [rsi - 1], '?'
    mov byte [rsi], '?'
    mov byte [rsi + 1], '!'
    mov byte [rsi + 2], 0x0a
    add rax, 3

    mov rdx, rax
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    mov rsi, buf
    syscall

    xor rax, rax
    ret