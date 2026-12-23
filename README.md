# Register and Memory Operations Analyzer

**Source file:** `src/register_analyzer.asm`
**Language:** NASM, x86-64
**Environment:** SASM (x64 mode)

---

## A. Project Overview

This assignment studies how an x86-64 processor stores and processes data at the lowest level. The program is a set of small experiments whose results are inspected in the SASM debugger.

The purpose of the analyzer is to show:

- how registers of different sizes share the same storage;
- how an instruction can find its operands (addressing modes);
- how arithmetic changes the processor flags;
- how bitwise operations change individual bits.

| Part | What the program does |
|---|---|
| 1. Registers | Loads variables of different sizes; modifies AL, AX and EAX and saves RAX after each step |
| 2. Addressing | Uses register, immediate, direct, indirect, based-indexed and displacement addressing on an array |
| 3. Flags | Performs `25 - 25`, `3 - 5` and `127 + 1` to change ZF, CF, SF and OF |
| 4. Bitwise | Performs AND, OR, XOR and NOT on 8-bit values |

Repository structure:

```
assignment2-register-analyzer/
├── src/
│   └── register_analyzer.asm
├── docs/
│   └── screenshots/
├── README.md
└── .gitignore
```

All results are calculated by instructions and stored in `.bss` variables. The program prints nothing to the console.

---

## B. Register Organization

### General-purpose registers

General-purpose registers hold data, addresses and intermediate results. This program uses RAX, RBX, RCX and RDX. Each one has smaller parts with their own names:

| 64-bit | 32-bit (bits 0–31) | 16-bit (bits 0–15) | High byte (bits 8–15) | Low byte (bits 0–7) |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

These are not separate registers. AL is the lowest byte of RAX, so changing AL also changes AX, EAX and RAX.

```
RAX = 12 34 56 78 9A BC DE F0
                  |---EAX---|
                        |-AX-|
                        AH AL
```

### Task 1: register assignment

| Instruction | Result | Operand size |
|---|---|---|
| `mov rax, [value_a]` | RAX = 100 | 64 bits |
| `mov rbx, [value_b]` | RBX = 250 | 64 bits |
| `mov rcx, [value_c]` | RCX = 500 | 64 bits |
| `mov al, [byte_data]` | AL = 0x3A | 8 bits |
| `mov dx, [word_data]` | DX = 0x1234 | 16 bits |

The register size must match the variable size: `dq` is 8 bytes, `dw` is 2 bytes and `db` is 1 byte. Loading AL replaces the low byte of the 100 (0x64) already in RAX, so RAX becomes 0x3A.

### Task 2: register relationships

After loading `0x123456789ABCDEF0` into RAX:

| Register | Value |
|---|---|
| RAX | 0x123456789ABCDEF0 |
| EAX | 0x9ABCDEF0 |
| AX | 0xDEF0 |
| AH | 0xDE |
| AL | 0xF0 |

| Step | RAX before | RAX after | What changed |
|---|---|---|---|
| `mov al, 0x55` | 0x123456789ABCDEF0 | 0x123456789ABCDE**55** | Only bits 0–7 |
| `mov ax, 0x1122` | 0x123456789ABCDE55 | 0x123456789ABC**1122** | Only bits 0–15 |
| `mov eax, 0xAABBCCDD` | 0x123456789ABC1122 | 0x**00000000AABBCCDD** | Bits 0–31 written, bits 32–63 cleared |

The program repeats the idea in the other registers, starting from the same value:

| Instruction | Result |
|---|---|
| `mov bh, 0x55` | RBX = 0x123456789ABC55F0 |
| `mov cx, 0x1122` | RCX = 0x123456789ABC1122 |
| `mov edx, 0xAABBCCDD` | RDX = 0x00000000AABBCCDD |

**Why does writing to EAX clear the upper 32 bits of RAX?** It is a rule of the x86-64 architecture: the result of a 32-bit operation is zero-extended to 64 bits. If the old upper half were kept, every 32-bit instruction would depend on the previous value of the whole register, and the processor would have to wait for it and merge the two parts. Zero-extension removes this dependency and makes out-of-order execution easier. Writes to 8-bit and 16-bit registers keep the other bits, as they did on earlier x86 processors.

**Screenshots: before and after each modification**

![Initial RAX value](docs/screenshots/01_rax_initial.png)
![RAX after modifying AL](docs/screenshots/02_rax_after_al.png)
![RAX after modifying AX](docs/screenshots/03_rax_after_ax.png)
![RAX after modifying EAX](docs/screenshots/04_rax_after_eax.png)

### Special-purpose registers

| Register | Role |
|---|---|
| RIP | Holds the address of the next instruction to execute |
| RFLAGS | Holds status bits (ZF, CF, SF, OF and others) and control bits |
| RSP | Points to the top of the stack; changed by `push`, `pop`, `call` and `ret` |
| RBP | Usually marks the base of the current stack frame, giving a fixed point for local variables |
| CS | Selects the code segment; also determines the processor mode and privilege level |
| DS | Selects the data segment |
| SS | Selects the stack segment |
| ES | Extra segment, historically used as the destination in string operations |

In 64-bit mode the base addresses of CS, DS, SS and ES are treated as zero, so memory is flat and these registers are mostly historical. The program does not modify them.

**General-purpose or special?**

- *Used for calculations:* RAX, RBX, RCX, RDX, RSI, RDI and R8–R15.
- *Technically general-purpose, but with a reserved role:* RSP (stack) and RBP (stack frame).
- *Special-purpose only:* RIP, RFLAGS and the segment registers. RIP cannot be the destination of `mov`.

**How RIP changes.** When an instruction executes, RIP moves forward by the length of that instruction in bytes. x86-64 instructions have different lengths, so the step is not constant:

| Instruction | Length | Change in RIP |
|---|---|---|
| `push rbx` | 1 byte | +1 |
| `mov rbp, rsp` | 3 bytes | +3 |
| `mov rax, [value_a]` | 7 bytes | +7 |
| `mov rax, 0x123456789ABCDEF0` | 10 bytes | +10 |

Instructions such as `jmp`, `call` and `ret` load a completely new address into RIP.

**RSP and RFLAGS.** RSP decreases by 8 after `push rbx` and increases by 8 after `pop rbx`, because the stack grows toward lower addresses. RFLAGS changes after arithmetic and logical instructions, but not after `mov`.

![RIP, RSP and RFLAGS](docs/screenshots/05_rip_rsp_rflags.png)

---

## C. Addressing Modes

### Register and immediate addressing

| Instruction | Destination | Source | Mode | Result |
|---|---|---|---|---|
| `mov rax, rbx` | RAX | RBX | Register | RAX = 250 |
| `mov rcx, 100` | RCX | constant 100 | Immediate | RCX = 100 |
| `mov rdx, 0x1234` | RDX | constant 0x1234 | Immediate | RDX = 0x1234 |

In NASM the destination is written first and the source second. A register operand is read from a register, so its value can change while the program runs. An immediate operand is a constant encoded inside the instruction, so it is fixed and can only be a source.

### How a memory address is calculated

```
effective address = base + index * scale + displacement
```

- **Base:** a register with the starting address (RBX).
- **Index:** a register with the element number (RCX).
- **Scale:** 1, 2, 4 or 8, normally the element size. Here it is 8 because a `dq` element takes 8 bytes.
- **Displacement:** a constant number of bytes added to the address.

### Accessing `numbers dq 10, 20, 30, 40, 50`

| Mode | Instruction | Offset from array start | Element | Value | Stored in |
|---|---|---|---|---|---|
| Direct | `mov rax, [numbers]` | 0 | `numbers[0]` | 10 | `direct_result` |
| Register indirect | `mov rax, [rbx]` | 0 | `numbers[0]` | 10 | `indirect_result` |
| Based-indexed, RCX = 2 | `mov rax, [rbx + rcx*8]` | 2·8 = 16 | `numbers[2]` | 30 | `indexed_third` |
| Based-indexed, RCX = 3 | `mov rax, [rbx + rcx*8]` | 3·8 = 24 | `numbers[3]` | 40 | `indexed_fourth` |
| Base + displacement | `mov rax, [rbx + 8]` | 8 | `numbers[1]` | 20 | `second_element` |
| Base + index + displacement, RCX = 1 | `mov rax, [rbx + rcx*8 + 8]` | 1·8 + 8 = 16 | `numbers[2]` | 30 | `third_element` |
| Base + index + displacement, RCX = 2 | `mov rax, [rbx + rcx*8 + 16]` | 2·8 + 16 = 32 | `numbers[4]` | 50 | `fifth_element` |

The array address is loaded with `lea rbx, [numbers]`. `lea` calculates an address and does not read memory, while `mov` with the same brackets would load the value 10.

The program uses `default rel`, so labels such as `[numbers]` are encoded relative to RIP. This is the usual form of direct addressing in 64-bit code.

![Array and stored results in memory](docs/screenshots/06_memory_access.png)
![Remaining stored results, including fifth_element](docs/screenshots/06_memory_access_2.png)

---

## D. Processor Flags

| Flag | Meaning |
|---|---|
| ZF (Zero) | 1 when the result is zero |
| CF (Carry) | 1 when an unsigned operation produces a carry or a borrow |
| SF (Sign) | Copy of the most significant bit of the result |
| OF (Overflow) | 1 when a signed result does not fit in the operand size |

### Results

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 − 25 | 0 | 1 | 0 | 0 | 0 |
| 3 − 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

SASM lists only the flags that are set, so a flag missing from the list equals 0. PF, AF and IF may also appear; they are not part of this experiment.

### Explanation

**25 − 25.** Every bit of the result is 0, so ZF = 1.

**3 − 5, Carry Flag.** As unsigned numbers, 3 is smaller than 5, so the subtraction needs a borrow from outside the 16-bit register. CF = 1 records this borrow. The result wraps around: 65536 + 3 − 5 = 65534 = 0xFFFE.

**3 − 5, Sign Flag.** 0xFFFE is `1111 1111 1111 1110` in binary. Its most significant bit (bit 15) is 1, so SF = 1. As a signed number the value is −2. This fits in 16 bits, so OF = 0.

**127 + 1.** A signed 8-bit number ranges from −128 to 127. The value 127 is `0111 1111`; adding 1 gives `1000 0000`, which means −128. Two positive numbers produced a negative result, so OF = 1. The sign bit is 1, so SF = 1.

### Signed overflow and unsigned carry

The processor performs one binary addition and sets both flags. The programmer chooses which flag to check, depending on how the numbers are interpreted.

- **CF** is for unsigned numbers. 127 + 1 = 128 fits in the range 0–255, so CF = 0.
- **OF** is for signed numbers. 128 does not fit in the range −128 to 127, so OF = 1.

For 3 − 5 the situation is reversed: the unsigned result is out of range (CF = 1), while the signed result −2 is valid (OF = 0).

### Why the combinations differ

Each flag answers a separate question about the same result: is it zero, was there a carry or borrow, is the top bit set, and is the signed result out of range? The operations have different operands, results and sizes, so the answers differ.

![Flags after 25 - 25](docs/screenshots/07_flags_zf.png)
![Flags after 3 - 5](docs/screenshots/08_flags_cf_sf.png)
![Flags after 127 + 1](docs/screenshots/09_flags_of.png)

---

## E. Bitwise Operations

| Operation | Operand A | Operand B | Result | A (binary) | B (binary) | Result (binary) |
|---|---|---|---|---|---|---|
| AND | 0x3C | 0x0F | 0x0C | `0011 1100` | `0000 1111` | `0000 1100` |
| OR | 0x3C | 0x0F | 0x3F | `0011 1100` | `0000 1111` | `0011 1111` |
| XOR | 0x3C | 0x0F | 0x33 | `0011 1100` | `0000 1111` | `0011 0011` |
| NOT | 0x3C | — | 0xC3 | `0011 1100` | — | `1100 0011` |

Bits are numbered from 0 on the right.

- **AND** gives 1 only when both bits are 1. Bits 2 and 3 remain set. It is used to clear or select bits with a mask.
- **OR** gives 1 when at least one bit is 1. Bits 0–5 are set. It is used to turn bits on.
- **XOR** gives 1 when the bits are different. The operands differ in bits 0, 1, 4 and 5. It is used to toggle bits.
- **NOT** has one operand and inverts every bit: 0 becomes 1 and 1 becomes 0. Bits 0, 1, 6 and 7 are set in the result.

The results are stored in `and_result`, `or_result`, `xor_result` and `not_result`.

**Flags.** AND, OR and XOR set ZF, SF and PF according to the result and clear CF and OF. NOT changes no flags because the instruction set defines it that way: it only inverts bits and cannot produce a carry or an overflow. In the debugger RFLAGS is the same before and after `not al`.

![AND result](docs/screenshots/10_and.png)
![OR result](docs/screenshots/11_or.png)
![XOR result](docs/screenshots/12_xor.png)
![NOT result](docs/screenshots/13_not.png)

---

## F. Instructions to Compile and Run

**Required configuration**

- SASM installed on 64-bit Windows or Linux
- In the SASM settings, on the build tab: assembler **NASM**, mode **x64**

**Open and run**

1. Start SASM and open `src/register_analyzer.asm` from the File menu.
2. Build and run the program. It should finish without errors. The output window stays empty because the program prints nothing.

**Debug**

1. Set breakpoints by clicking next to the line number. Use the lines that store a result, such as `mov [zero_result], rax` or `mov [and_result], al`. To check the array results, use the line `mov rax, 25`.
2. Start debugging and turn on the registers and memory panels in the Debug menu.
3. Continue from breakpoint to breakpoint. The highlighted line has *not* been executed yet, so the panels show the result of the previous instruction.
4. In the memory panel, enter variable names such as `fifth_element` or `xor_result` and choose the matching size: `q` for 8 bytes, `w` for 2 bytes, `b` for 1 byte.

---

## G. Reflection

In this assignment I learned that RAX, EAX, AX, AH and AL are different views of the same storage. The most unexpected detail was that writing to AL or AX keeps the rest of RAX, while writing to EAX clears its upper half. I also saw how addressing modes give access to memory: a base register points to the array, the index chooses the element, and the scale converts the element number into bytes. The displacement adds a fixed offset.

Processor flags are important because conditional jumps such as `je`, `jb` and `jl` depend on them, so comparisons and loops would not work without them. Bitwise operations are used for masks, permissions, device control and packing several values into one byte. The main difficulties were matching operand sizes, remembering that the index must be multiplied by 8, and inspecting flags at the correct moment, before another instruction changes them.
