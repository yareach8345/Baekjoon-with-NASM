STDIN equ 0x00
STDOUT equ 0x01

SYS_READ equ 0x00
SYS_WRITE equ 0x01

YEAR_DIF equ 2541 - 1998

section .bss
    buf resb 8
    buf_size equ $ - buf

section .text
global main

; =========================
; description - 문자열로부터 정수
; input
;   - rsi : 문자열의 시작 주소
; output
;   - rax : 파싱된 정수
; destroy 
;   -  rax, rdx
; descript 
;   - 다음 문자가 숫자가 아닐 경우 루프를 종료한다
; =========================
string_to_number:
    push rbp
    mov rbp, rsp

    mov rax, 0
    string_to_number_loop:
        mov rdx, 10
        mul rdx

        movzx rdx, byte [rsi]
        sub rdx, '0'

        add rax, rdx

        inc rsi
        cmp byte [rsi], '0' 
        jl string_to_number_loop_end
        cmp byte [rsi], '9' 
        jg string_to_number_loop_end

        jmp string_to_number_loop
    string_to_number_loop_end:

    mov rsp, rbp
    pop rbp
    ret

; =========================
; description - 정수로부터 문자열
; input
;   - rax : 문자열로 변환될 주소
;   - rdi : 문자열이 저장될 버퍼의 시작주소
; output
;   - rax : 문열의 길이
; destroy 
;   -  rax, rcx, r11, rdx
; =========================
number_to_string:
    push rbp
    mov rbp, rsp

    mov rcx, 0
    number_to_string_loop:
        mov rdx, 0
        mov r11, 10
        div r11

        add rdx, '0'
        push rdx

        inc rcx

        cmp rax, 0
        je number_to_string_loop_end
        jmp number_to_string_loop
    number_to_string_loop_end:

    mov rax, rcx
    mov rcx, 0
    write_buffer_loop:
        pop rdx

        push rdi
        add rdi, rcx
        mov byte [rdi], dl
        pop rdi
        
        inc rcx
        cmp rax, rcx
        je write_buffer_loop_end
        jmp write_buffer_loop
    write_buffer_loop_end:

    mov rsp, rbp
    pop rbp
    ret

main:
    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, buf
    mov rdx, buf_size
    syscall

    call string_to_number

after_parsing:

    sub rax, YEAR_DIF

after_transfer:

    mov rdi, buf
    call number_to_string

after_to_string:

    add rdi, rax
    mov byte [rdi], 0x0a
    inc rax

    mov rdx, rax
    mov rsi, buf
    mov rax, SYS_WRITE
    mov rdi, STDOUT

    syscall

    xor rax, rax
    ret