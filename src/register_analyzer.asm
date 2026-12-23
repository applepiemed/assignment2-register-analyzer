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


;Part A
    mov rbx, [value_b]              ; give RBX a known value (250)
    mov rax, rbx                    ; register addressing: RAX = 250
    mov rcx, 100                    ; immediate addressing: RCX = 100
    mov rdx, 0x1234                 ; immediate addressing: RDX = 0x1234

;Part B, Task 1
    mov rax, [numbers]              ; direct: numbers[0] = 10
    mov [direct_result], rax

;Part B, Task 2
    lea rbx, [numbers]              ; RBX = address of the array
    mov rax, [rbx]                  ; register indirect: numbers[0] = 10
    mov [indirect_result], rax

;Part B, Task 3
    mov rcx, 2                      ; index = element number
    mov rax, [rbx + rcx*8]          ; base + 2*8: numbers[2] = 30
    mov [indexed_third], rax
    mov rcx, 3
    mov rax, [rbx + rcx*8]          ; base + 3*8: numbers[3] = 40
    mov [indexed_fourth], rax

;Part B, Task 4
    mov rax, [rbx + 8]              ; base + 8 bytes: numbers[1] = 20
    mov [second_element], rax

    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]      ; base + 1*8 + 8 = +16: numbers[2] = 30
    mov [third_element], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8 + 16]     ; base + 2*8 + 16 = +32: numbers[4] = 50
    mov [fifth_element], rax
;Part 3: processor flags
    mov rax, 25
    sub rax, 25                     ; result 0: ZF=1 CF=0 SF=0 OF=0
    mov [zero_result], rax          ; MOV does not change flags

    mov ax, 3
    sub ax, 5                       ; AX = 0xFFFE: ZF=0 CF=1 SF=1 OF=0
    mov [borrow_result], ax

    mov al, 127                     ; largest signed 8-bit value
    add al, 1                       ; AL = 0x80: ZF=0 CF=0 SF=1 OF=1
    mov [overflow_result], al
;Part 4: bitwise operations
    mov al, [bit_a]
    and al, [bit_b]                 ; 1 only if both bits are 1: 0x0C
    mov [and_result], al

    mov al, [bit_a]
    or  al, [bit_b]                 ; 1 if at least one bit is 1: 0x3F
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]                 ; 1 if the bits are different: 0x33
    mov [xor_result], al

    mov al, [bit_a]
    not al                          ; inverts every bit: 0xC3, flags unchanged
    mov [not_result], al

    pop rbx                         ; restore RBX; RSP increases by 8
    xor eax, eax                    ; return code 0
    ret
