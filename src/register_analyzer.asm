default rel                         ; address variables relative to RIP

section .data
    ;Part 1
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ;Part 2
    numbers     dq 10, 20, 30, 40, 50

    ;Part 4
    bit_a       db 0x3C             ; 0011 1100b
    bit_b       db 0x0F             ; 0000 1111b

section .bss
    rax_initial     resq 1          ; RAX after each step of Task 2
    rax_after_al    resq 1
    rax_after_ax    resq 1
    rax_after_eax   resq 1


    direct_result   resq 1          ; values read from the array
    indirect_result resq 1
    indexed_third   resq 1
    indexed_fourth  resq 1
    second_element  resq 1
    third_element   resq 1
    fifth_element   resq 1


    zero_result     resq 1          ; arithmetic results
    borrow_result   resw 1
    overflow_result resb 1

    and_result      resb 1          ; bitwise results
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global main

main:
    mov rbp, rsp                    ; for correct debugging in SASM
    push rbx                        ; preserve RBX; RSP decreases by 8

;Task 1
    mov rax, [value_a]              ; RAX = 100
    mov rbx, [value_b]              ; RBX = 250
    mov rcx, [value_c]              ; RCX = 500
    xor edx, edx                    ; clear RDX so that DX is easy to see
    mov al, [byte_data]             ; AL = 0x3A, only the low byte of RAX changes
    mov dx, [word_data]             ; DX = 0x1234

;Task 2
    mov rax, 0x123456789ABCDEF0
    mov [rax_initial], rax

    mov al, 0x55                    ; changes bits 0-7 only
    mov [rax_after_al], rax         ; 0x123456789ABCDE55

    mov ax, 0x1122                  ; changes bits 0-15 only
    mov [rax_after_ax], rax         ; 0x123456789ABC1122

    mov eax, 0xAABBCCDD             ; writes bits 0-31 and clears bits 32-63
    mov [rax_after_eax], rax        ; 0x00000000AABBCCDD

    mov rbx, [rax_initial]          ; repeat the experiment in RBX, RCX, RDX
    mov rcx, rbx
    mov rdx, rbx
    mov bh, 0x55                    ; changes bits 8-15 only
    mov cx, 0x1122                  ; changes bits 0-15 only
    mov edx, 0xAABBCCDD             ; clears the upper half of RDX

    pop rbx                         ; restore RBX; RSP increases by 8
    xor eax, eax                    ; return code 0
    ret
