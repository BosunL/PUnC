# PUnC: a 16-bit LC-3 computer in Verilog

PUnC (Princeton University Computer) is a multicycle 16-bit processor that runs a subset of the **LC-3** instruction set. We designed the datapath and the finite-state controller, wrote them in Verilog, and debugged them in Vivado with our own testbenches and waveforms until the machine ran LC-3 programs from start to `HALT`.

Final lab for **ECE 206: Contemporary Logic Design** at Princeton University, Fall 2025, by **Olatunbosun Lapite** and **Musse Woldu**.

🌐 **[Interactive write-up on my portfolio](https://bosunl.github.io/projects/punc)**: decode any instruction and step through the program below.

> **About the source code:** this lab is reused in the course, so the Verilog isn't public. This repo documents the design, the control logic, and the test program. I'm happy to walk through the code in an interview.

---

## At a glance

| | |
|---|---|
| Word size | 16 bits |
| Memory | 128 words × 16 bits |
| Registers | 8 general-purpose (R0–R7), plus PC, IR, an indirect-address register, and N/Z/P condition codes |
| Instructions | `ADD` `AND` `NOT` `BR` `JMP`/`RET` `JSR` `JSRR` `LD` `LDI` `LDR` `LEA` `ST` `STI` `STR` `HALT` |
| Control | 23-state FSM driving 19 control signals |
| Tools | Verilog, Xilinx Vivado (simulation, testbenches, waveforms) |

## The datapath

<p align="center">
  <img src="images/datapath.jpg" alt="Hand-drawn PUnC datapath: PC, IR, memory, register file, ALU, condition codes, indirect register and the multiplexers between them" width="520">
</p>

Our hand-drawn datapath. Every arrow is a 16-bit bus or a register address, and every trapezoid is a multiplexer the controller sets each cycle:

- **Memory** (128 × 16) with one read port for the PC or a computed address, and one write port.
- **Register file** (8 × 16) with two read ports and one write port. The write address comes from `IR[11:9]` or is fixed at R7 for subroutine calls.
- **ALU** that adds, ANDs, or NOTs. Its second input can be a register or a sign-extended 5-, 6-, 9- or 11-bit offset from the instruction.
- **PC** loads from PC + 1, the ALU (PC + offset), or a register (`JMP`, `RET`, `JSRR`).
- **N/Z/P** condition codes are set from the ALU result or from data loaded from memory.
- **Indirect register** holds the address read in the first step of `LDI`/`STI`, so the second step can use it.

## The controller

Every instruction goes **FETCH → DECODE → execute**. FETCH loads `IR` from memory at the PC, and DECODE increments the PC. Most instructions then finish in a single execute state. `JSR`, `JSRR`, `LDI` and `STI` need two (for example, `LDI` reads memory once for the address and again for the data). That makes 23 states in all:

| Group | States |
|---|---|
| Fetch / decode | `FETCH`, `DECODE` |
| Arithmetic | `ADD`, `ADD` (immediate), `AND`, `AND` (immediate), `NOT` |
| Control flow | `BR`, `JMP`, `JSR` ×2, `JSRR` ×2 |
| Loads | `LD`, `LDI` ×2, `LDR`, `LEA` |
| Stores | `ST`, `STI` ×2, `STR` |
| System | `HALT` |

Before writing any Verilog, we filled in this table of what each of the 19 control signals must be in every state:

<p align="center">
  <img src="images/control-table.jpg" alt="Spreadsheet of the 19 control signals (rows) for each of the 23 controller states (columns)" width="100%">
</p>

The signals fall into two groups:

- **Load enables:** `ir_en`, `pc_en`, `n_en`, `z_en`, `p_en`, `indir_en`, `RF_w_en`, `m_w_en`
- **Mux selects:** register read and write addresses, register write data, PC source, memory read and write address, ALU inputs and function, and the condition-code source

The controller's outputs depend only on the current state (a Moore machine). Every signal defaults to 0 at the top of the output logic, so no state can accidentally latch an old value.

## The test program

[`program/max.asm`](program/max.asm) walks through an array and stores the largest value. LC-3 has no subtract instruction, so the comparison computes `current − max` as `current + (NOT max) + 1`, then branches on the sign. [`program/max.hex`](program/max.hex) is the same program as machine code, one word per line, loaded at address `x0000`.

On PUnC it halts after **57 instructions** with **19 (`x0013`)** stored at address 26, the largest of `5, 12, 3, 19, 7, 8`.

<p align="center">
  <img src="images/program-runner.jpg" alt="The program after HALT: 57 steps, R0 = x0013, and x0013 stored at line 26" width="100%">
</p>

*The same program in the step-through runner on my portfolio, after `HALT`.*

<p align="center">
  <img src="images/decoder.jpg" alt="The instruction decoder splitting x6040 into opcode 0110 (LDR), DR 000, BaseR 001 and offset6 000000" width="100%">
</p>

*The portfolio's decoder splits any instruction into its fields. Here `x6040` is `LDR R0, R1, #0`.*

## Challenges

- **Bugs that don't crash.** A wrong mux select doesn't stop the machine. It keeps running and quietly computes the wrong value. Our datapath bugs took weeks to find, by comparing register and memory values against hand traces in the waveform viewer.
- **19 signals × 23 states.** One wrong cell in the control table breaks a single instruction in a single case. Filling in the table before writing any code made it much easier to check the Verilog against the design.
- **Two trips to memory.** `LDI` and `STI` read an address from memory, then use it. We added the indirect register so the first read survives into the second state.
- **No subtract instruction.** The test program negates with `NOT` and `+1` (two's complement) to compare values.

## Credits

Olatunbosun Lapite and Musse Woldu, ECE 206, Princeton University. LC-3 is the instruction set from Patt & Patel, *Introduction to Computing Systems*.
