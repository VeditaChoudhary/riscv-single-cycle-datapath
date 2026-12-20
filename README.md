# Single-cycle RISC-V datapath (R-type) in Verilog

![Simulation](https://github.com/VeditaChoudhary/riscv-single-cycle-datapath/actions/workflows/simulate.yml/badge.svg)

A single-cycle RISC-V processor datapath that executes the RV32I register–register (R-type) instructions, written in Verilog for a Xilinx FPGA flow. Each clock, it fetches an instruction, decodes it, reads two registers, runs the ALU and writes the result back.

## Datapath

```mermaid
flowchart LR
    PC[Fetch<br/>program counter] --> IM[Instruction memory<br/>16 × 32-bit, block RAM]
    IM --> DEC[Decode<br/>rs1 · rs2 · rd · funct3 · funct7]
    DEC --> RF[Register file<br/>32 registers]
    DEC --> CU[Control unit<br/>ALU operation]
    RF -->|rs1, rs2| ALU[Execute<br/>ALU + N Z C V flags]
    CU -->|alu_ctrl| ALU
    ALU --> WB[Write back]
    WB -->|result → rd| RF
```

| Module | File | What it does |
|---|---|---|
| Fetch | `src/fetch.v` | Program counter; advances one instruction per clock, resets to 0 |
| Instruction memory | `src/instr_mem.v` | Synchronous block RAM loaded from `instructions.mem` |
| Decode | `src/decode.v` | Splits the instruction into fields; connects the register file and control unit |
| Register file | `src/register_file.v` | 32 registers, two combinational reads, one write per clock |
| Control unit | `src/control.v` | Maps opcode / funct3 / funct7 to a 4-bit ALU operation |
| Execute | `src/execute.v` | Feeds both register operands to the ALU |
| ALU | `src/alu.v` | Parameterized width; one shared adder for add/subtract; negative, zero, carry and overflow flags |
| Write back | `src/write_back.v` | Sends the ALU result to the destination register |
| Top level | `src/data_path.v` | Wires the stages together |

## Supported instructions

| Instruction | funct3 | funct7 | Operation |
|---|---|---|---|
| `add` | 000 | 0000000 | rd = rs1 + rs2 |
| `sub` | 000 | 0100000 | rd = rs1 − rs2 |
| `sll` | 001 | 0000000 | rd = rs1 << rs2[4:0] |
| `slt` | 010 | 0000000 | rd = (rs1 < rs2) signed |
| `sltu` | 011 | 0000000 | rd = (rs1 < rs2) unsigned |
| `xor` | 100 | 0000000 | rd = rs1 ^ rs2 |
| `srl` | 101 | 0000000 | rd = rs1 >> rs2[4:0] (logical) |
| `sra` | 101 | 0100000 | rd = rs1 >>> rs2[4:0] (arithmetic) |
| `or` | 110 | 0000000 | rd = rs1 \| rs2 |
| `and` | 111 | 0000000 | rd = rs1 & rs2 |

**ALU design notes**
- Subtraction reuses the adder: `x − y = x + ~y + 1`. The carry flag is the adder's carry-out (for subtraction, 1 means no borrow).
- Overflow is set when both adder inputs share a sign that the result doesn't.
- Signed `slt` uses `N xor V` from the subtraction, so it stays correct when the subtraction overflows; `sltu` uses the borrow.

## Verification

| Testbench | What it checks | Result |
|---|---|---|
| `tb/tb_data_path_check.v` | Runs the 16-instruction program in `instructions.mem`; for each instruction checks the ALU result **and** that it was written to `rd`, against a reference model of the ISA | 16 / 16 pass |
| `tb/tb_alu.v` | Every ALU operation on every pair of 4-bit inputs, including all four flags | 2,560 / 2,560 pass |
| `tb/tb_data_path.v` | Original course testbench (clock and reset only, for viewing waveforms) | — |

GitHub Actions reruns both self-checking testbenches on every push (badge above). The full output is in [`results/sim_output.txt`](results/sim_output.txt).

![Waveform: pc, instruction and alu_result over the 16-instruction program](results/waveform.png)

## Run it

**Icarus Verilog**
```bash
cd src
iverilog -g2012 -o sim *.v ../tb/tb_data_path_check.v && vvp sim
iverilog -g2012 -o alu_sim alu.v ../tb/tb_alu.v && vvp alu_sim
```
(Run from `src/` so `$readmemh` finds the `.mem` files.)

**Vivado:** add `src/` as design sources (including both `.mem` files), `tb/` as simulation sources and `xdc/constraints.xdc` as constraints; set `tb_data_path_check` as the simulation top and run behavioral simulation.

## Notes and limits

- R-type only: no immediates, loads/stores or branches yet.
- Instruction memory reads on the clock edge, so each instruction reaches the ALU one cycle after its address is on the PC.
- `x0` is not hardwired to zero in the provided register file; the test program never writes it.
- Natural next steps: I-type immediates, load/store with a data memory, branches, then a 5-stage pipeline with forwarding.

## Credits

Course project for ECE-T380 at Drexel University. Module templates, `instr_mem.v`, `register_file.v`, the test program and constraints are from the Drexel DISCO Lab (MIT License; see file headers).
