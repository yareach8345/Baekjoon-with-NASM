STDIN equ 0x00
STDOUT equ 0x01

SYS_READ equ 0x00
SYS_WRITE equ 0x01

section .bss
    buf resb 32
    buf_size equ $ - buf

    nums resq 2
    nums_size equ $ - nums

section .text

global main

; =========================
; description - 문자열로부터 정수
; input
;   - rsi : 문자열의 시작 주소
; output
;   - rax : 파싱된 정수
;   - rcx : 숫자의 자리 수, 파싱된 문자열의 길자
; destroy 
;   - rcx, rax, r11
; descript 
;   - 다음 문자가 숫자가 아닐 경우 루프를 종료한다
; =========================
parse_number:
    ; 프롤로그
    push rbp
    mov rbp, rsp

    push rdx

    mov rax, 0
    mov rcx, 0
    parsing_loop:
        movzx r11, byte [rsi + rcx]
        sub r11, '0'

        mov rdx, 10
        mul rdx
        add rax, r11

        add rcx, 1

        ; 다음 문자가 0혹은 공백일 경우 루프를 종료한다.
        cmp byte [rsi + rcx], '0'
        jl parsing_loop_end
        cmp byte [rsi + rcx], '9'
        jg parsing_loop_end

        jmp parsing_loop
    parsing_loop_end:

    pop rdx

    ; 에필로그
    mov rsp, rbp
    pop rbp
    ret

; =========================
; description - 정수를 문자열로 변수
; input
;   - rax : 파싱할 정수
;   - rdi : 문자열이 저장될 버퍼의 시작 주소
;   - r11 : 정수의 부호(1이면 음수, 0이면 양수)
; output
;   - rax : 문열의 길이
; destroy 
;   - rcx, rax, rdi
; descript 
;   - rax는 1의 자리수까지의 문자열의 길이를 반환한다.
; =========================
number_to_string:
    ; 프롤로그
    push rbp
    mov rbp, rsp

    push rbx
    mov rbx, 10

    mov rcx, 0

    cmp r11, 1
    jne not_negative
    neg rax
    not_negative:

    ;1의 자리수부터 스택에 저리
    push_stack_loop:
        mov rdx, 0
        div rbx

        add rdx, '0' ;나머지(현재 자리수)를 문자로 변환
        push rdx

        inc rcx

        cmp rax, 0
        je push_stack_loop_end

        jmp push_stack_loop
    push_stack_loop_end:

    cmp r11, 1
    jne negative_sign_is_not_needed
    inc rcx
    push '-'
    negative_sign_is_not_needed:

    mov rax, rcx ;문자열의 길이 저장
    mov rcx, 0
    write_to_buffer_loop:
        pop rdx
        mov [rdi + rcx], dl

        inc rcx
        cmp rcx, rax
        je write_to_buffer_loop_end

        jmp write_to_buffer_loop
    write_to_buffer_loop_end:

    ;에필로그
    pop rbx

    mov rsp, rbp
    pop rbp
    ret

; =========================
; description - 정수를 문자열로 변수
; input
;   - rax : 출력할 정수
; destroy 
;   - rcx, rax, rdi
; descript 
;   - 숫자와 함께 개행문자와 널문자를 출력한다.
; =========================
print_number:
    ;프롤로그
    push rbp
    mov rbp, rsp

    sub rsp, 32
    mov rdi, rsp

    call number_to_string

    push rdi
    add rdi, rax
    mov byte [rdi], 0x0A ;개행문자 추가
    add rax, 1 ;개행문자 길이 추가
    pop rdi

    mov rsi, rdi
    mov rdx, rax
    mov rax, SYS_WRITE
    mov rdi, STDOUT
    syscall

    ;에필로그
    mov rsp, rbp
    pop rbp
    ret

main:
    mov rax, SYS_READ
    mov rdi, STDIN
    mov rsi, buf
    mov rdx, buf_size
    syscall

    call parse_number
    mov qword [rel nums], rax

    add rsi, rcx
    inc rsi

    call parse_number
    mov qword [rel nums + 8], rax

    ; '{number} {number}' 형식의 숫자가 r11, r10에 저장됨

    ; 더하기
    mov rax, [rel nums]
    add rax, [rel nums + 8]
    mov r11, 0
    call print_number

    ; 빼기
    mov rax, [rel nums]
    mov rbx, [rel nums + 8]
    cmp rax, rbx
    jge sign_check_is_positive
    mov r11, 1
    jmp sign_check_end
    sign_check_is_positive:
    mov r11, 0
    sign_check_end:
    sub rax, rbx
    call print_number

    ; 곱하기
    mov rax, [rel nums]
    mul qword [rel nums + 8]
    mov r11, 0
    call print_number

    ; 나누기(몫)
    mov rax, [rel nums]
    mov rdx, 0
    mov rbx, [rel nums + 8]
    div rbx

    push rdx
    mov r11, 0
    call print_number
    pop rdx
    ; 나누기(나머지)

    mov rax, rdx
    mov r11, 0
    call print_number

    xor rax, rax
    ret