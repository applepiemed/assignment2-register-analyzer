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

    pop rbx                         ; restore RBX; RSP increases by 8
    xor eax, eax                    ; return code 0
    ret
