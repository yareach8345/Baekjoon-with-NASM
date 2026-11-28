STDIN equ 0x00
STDOUT equ 0x01

SYS_READ equ 0x00
SYS_WRITE equ 0x01

section .bss
    buf resb 16
    buf_size equ $ - buf

section .text
global main

; ==========================================
; description - 숫자를 문자로 바꾸어서 buf에 담는다
; input 
;   - rdi : 문자로 바꿀 숫자 (소수 계산을 위해 10^12을 곱한 산3자리 숫자)
;   - rsi : 문자열이 저장될 곳
; output 
;   - rax : 저장된 도자열의 길이
; distroy - rax, rcx, rdx, rsi, r10
; descript: buf의 마지막 문자 뒤에는 0이 저장됨
; ==========================================
num_to_string:
    ; 프롤로그
    push rbp 
    mov rbp, rsp

    ; rax는 나눌 숫자
    mov rax, rdi

    ; 10으로 나누면서 나머지를 buf에 저장
    ; 총 12자리가 저장됨
    mov rcx, 12 ; 12번 반복
    mov r10, 10
    num_to_string_loop:
        mov rdx, 0
        ; rcx에는 10이 들어있다.
        ; rdx = rax % 10
        ; rax = rax / 10
        div r10
        add rdx, '0'
        mov [rsi + 1 + rcx], dl
    loop num_to_string_loop

    ; 소숫점 추가
    mov [rsi + 1], byte '.'

    ; 1의자리수(마지막 숫자)추가
    mov rdx, 0
    div r10
    add rdx, '0'
    mov [rsi], dl

    ; 문자의 수 구하기
    mov rcx, 12 ; 12번 반복
    count_loop:
        cmp [rsi + 1 + rcx], byte '0'
        jne count_loop_end
    loop count_loop
    count_loop_end:

    ; 에필로그
    ; 반환값 저장
    cmp rcx, 0
    je no_fraction
    has_fraction:
        lea rax, [rcx + 2]
        jmp fraction_cmp_done
    no_fraction:
        mov rax, 1
    fraction_cmp_done:

    mov rsp, rbp
    pop rbp
    ret

main:
    ; 입력
    mov rax, SYS_READ
    mov rdi, STDIN
    lea rsi, [rel buf]
    mov rdx, buf_size
    syscall

    ; 곱할 수 저장
    movzx rax, byte [rel buf]
    sub rax, '0'
    movzx rcx, byte [rel buf + 2]
    sub rcx, '0'

    mov rdx, 1000000000000 ; 10 ^ 12
    mul rdx

    ; ; 곱셈 rdx:rax = rax * rcx
    div rcx

    ; rax의 숫자를 문자열로 변환
    mov rdi, rax
    lea rsi, [rel buf]
    call num_to_string

    ; 결과 출력
    mov rdx, rax
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    lea rsi, [rel buf]
    syscall

    xor rax, rax
    ret